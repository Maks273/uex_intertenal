//
//  LoggedInViewModel.swift
//  UEXiOS
//
//  Created by Maks Paidych on 01.12.2025.
//

import Combine
import Foundation
import LocalAuthentication
import SwiftUI

@MainActor
class LoggedInViewModel: ObservableObject {
    @Published var selectedTab: Tab = .home
    @Published private(set) var notificationsCount: Int = 0
    @Published private(set) var shouldLogout: Bool = false
    @Published private(set) var isLoggingOut: Bool = false
    @Published private(set) var isLoadingUserData = false
    @Published var errorMessage: String?
    @Published var accountFlowViewModel: AccountFlowViewModel
    /// When true, the view should navigate to 2FA setup (user logged in but has no 2FA). Cleared after navigation.
    @Published var shouldNavigateTo2FASetup = false
    private var hasPrompted2FASetupThisSession = false

    // Face ID / scene phase
    @Published var wasInBackground = false
    @Published var isFaceIdLocked = false
    @Published var isAuthenticatingFaceId = false
    @Published var isConfirmingDisableFaceId = false
    @Published var faceIdErrorMessage: String?

    let api: APIManagerProtocol
    let windowManager: WindowManager
    private let balancesRepository: BalancesRepository
    private var didPrefetchHolds = false

    /// True when main content (tabs, dashboard) should be hidden and loading overlay shown.
    var shouldShowLoadingOverlay: Bool {
        isLoadingUserData || shouldNavigateTo2FASetup
    }

    /// True when deposit/withdraw actions should be blocked (KYC not passed).
    var requiresKycForDepositWithdraw: Bool {
        !accountFlowViewModel.isKycTier1Passed
    }

    init(api: APIManagerProtocol, windowManager: WindowManager) {
        self.api = api
        self.windowManager = windowManager
        self.balancesRepository = BalancesRepository(api: api)

        let emptyUser = UserResponse(
            id: nil,
            email: nil,
            firstName: nil,
            lastName: nil,
            fullName: nil,
            phone: nil,
            isAddressVerified: false,
            isIdentityVerified: false,
            isSubVerified: false,
            profile: UserProfile(),
            verification: nil,
            picture: nil,
            pictureThumb: nil
        )

        self.accountFlowViewModel = AccountFlowViewModel(user: emptyUser, api: api)

        Task { await loadUserData() }
    }

    func loadUserData(retrying: Bool = false) async {
        guard !isLoadingUserData else { return }
        isLoadingUserData = true
        defer { isLoadingUserData = false }

        do {
            let response = try await api.getUser()
            let user = response.data
            self.accountFlowViewModel.user = user
            if !hasPrompted2FASetupThisSession && (user.profile?.is2faEnabled != true) {
                hasPrompted2FASetupThisSession = true
                shouldNavigateTo2FASetup = true
            }
        } catch is CancellationError {
            if !retrying {
                Task { @MainActor in
                    try? await Task.sleep(nanoseconds: 600_000_000)
                    await self.loadUserData(retrying: true)
                }
            } else {
                errorMessage = "Failed to load user data. Please try again."
            }
        } catch let urlError as URLError where urlError.code == .cancelled {
            if !retrying {
                Task { @MainActor in
                    try? await Task.sleep(nanoseconds: 600_000_000)
                    await self.loadUserData(retrying: true)
                }
            } else {
                errorMessage = "Failed to load user data. Please try again."
            }
        } catch let apiError as APIError where apiError.statusCode == 401 {
            if !retrying {
                Task { @MainActor in
                    try? await Task.sleep(nanoseconds: 600_000_000)
                    await self.loadUserData(retrying: true)
                }
            } else {
                errorMessage = "Failed to load user data. Please try again."
            }
        } catch {
            errorMessage = "Failed to load user data. Please try again."
            print("Error loading user data: \(error)")
        }
    }

    func logout() async {
        guard !isLoggingOut else { return }
        isLoggingOut = true
        defer { isLoggingOut = false }

        await PushNotificationManager.shared.removeFromBackend(api: api)
        do {
            _ = try await api.logout()
            KeychainManager.shared.logout()
            notificationsCount = 0
            windowManager.currentWindow = .launch
            shouldLogout = true
        } catch {
            KeychainManager.shared.logout()
            notificationsCount = 0
            windowManager.currentWindow = .launch
            shouldLogout = true
        }
    }

    func prefetchHolds() async {
        guard !didPrefetchHolds else { return }
        didPrefetchHolds = true
        _ = await balancesRepository.loadHolds(forceRefresh: true)
    }

    func refreshUserData() async {
        await loadUserData()
    }

    func clear2FASetupPrompt() {
        shouldNavigateTo2FASetup = false
    }

    /// Call when view is about to push 2FA setup. Returns true if navigation should proceed; clears the flag.
    func consume2FASetupNavigation() -> Bool {
        guard shouldNavigateTo2FASetup else { return false }
        shouldNavigateTo2FASetup = false
        return true
    }

    func clearFaceIdError() {
        faceIdErrorMessage = nil
    }

    func handleScenePhaseChange(_ phase: ScenePhase) {
        if isAuthenticatingFaceId || isConfirmingDisableFaceId { return }
        switch phase {
        case .background:
            wasInBackground = true
            isFaceIdLocked = accountFlowViewModel.isFaceIdEnabled
        case .inactive:
            break
        case .active:
            PushNotificationManager.shared.clearBadge()
            if wasInBackground {
                wasInBackground = false
                isFaceIdLocked = accountFlowViewModel.isFaceIdEnabled
                authenticateWithFaceIdIfNeeded()
            }
        @unknown default:
            break
        }
    }

    func authenticateWithFaceIdIfNeeded(force: Bool = false) {
        guard accountFlowViewModel.isFaceIdEnabled == true else { return }
        guard !isAuthenticatingFaceId else { return }
        if !force, isFaceIdLocked == false { return }
        let context = LAContext()
        var error: NSError?
        guard context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error) else {
            accountFlowViewModel.setFaceIdEnabled(false)
            faceIdErrorMessage = "Face ID is not available on this device."
            isFaceIdLocked = false
            return
        }
        isAuthenticatingFaceId = true
        context.evaluatePolicy(.deviceOwnerAuthentication, localizedReason: "Unlock") { [weak self] success, _ in
            Task { @MainActor in
                self?.isAuthenticatingFaceId = false
                self?.isFaceIdLocked = !success
            }
        }
    }

    func confirmDisableFaceIdWithBiometrics() {
        guard !isConfirmingDisableFaceId else { return }
        let context = LAContext()
        var error: NSError?
        guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) else {
            faceIdErrorMessage = "Face ID is not available on this device."
            return
        }
        isConfirmingDisableFaceId = true
        context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: "Confirm to disable Face ID") { [weak self] success, _ in
            Task { @MainActor in
                self?.isConfirmingDisableFaceId = false
                if success {
                    self?.accountFlowViewModel.confirmDisableFaceId()
                } else {
                    self?.faceIdErrorMessage = "Face ID verification failed."
                }
            }
        }
    }
}
