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
            let response = try await AsyncRetryHelper.withRetryOnce { try await api.getUser() }
            let user = response.data
            self.accountFlowViewModel.user = user
            let isTestUser = user.profile?.testUser == true
            if !hasPrompted2FASetupThisSession && (user.profile?.is2faEnabled != true) && !isTestUser {
                hasPrompted2FASetupThisSession = true
                shouldNavigateTo2FASetup = true
            }
        } catch {
            if (error as? APIError)?.statusCode == 401 {
                KeychainManager.shared.logout()
                NotificationCenter.default.post(name: .forceLogout, object: nil)
                windowManager.currentWindow = .launch
                return
            }
            errorMessage = APIError.userFacingMessage(from: error)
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

    /// Scene phase: lock on background. When returning to active, SceneDelegate shows blur + Face ID (Binance-style); we only clear state.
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
            wasInBackground = false
            isFaceIdLocked = false
        @unknown default:
            break
        }
    }

    /// Call when LoggedInView appears. Ensures Face ID runs on cold start (kill → open) when Face ID is enabled. Only runs once per app launch.
    private var hasTriggeredFaceIdOnAppearThisSession = false

    func requireFaceIdOnAppearIfEnabled() {
        guard accountFlowViewModel.isFaceIdEnabled else { return }
        guard !hasTriggeredFaceIdOnAppearThisSession else { return }
        hasTriggeredFaceIdOnAppearThisSession = true
        isFaceIdLocked = true
        authenticateWithFaceIdIfNeeded()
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
