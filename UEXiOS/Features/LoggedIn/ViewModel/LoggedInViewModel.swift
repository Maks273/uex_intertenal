//
//  LoggedInViewModel.swift
//  UEXiOS
//
//  Created by Maks Paidych on 01.12.2025.
//

import Combine
import Foundation

@MainActor
class LoggedInViewModel: ObservableObject {
    @Published var selectedTab: Tab = .home
    @Published private(set) var notificationsCount: Int = 0
    @Published private(set) var shouldLogout: Bool = false
    @Published private(set) var isLoggingOut: Bool = false
    @Published private(set) var isLoadingUserData = false
    @Published var errorMessage: String?
    @Published var accountFlowViewModel: AccountFlowViewModel

    let api: APIManagerProtocol
    let windowManager: WindowManager
    private let balancesRepository: BalancesRepository
    private var didPrefetchHolds = false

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

    func loadUserData() async {
        guard !isLoadingUserData else { return }
        isLoadingUserData = true
        defer { isLoadingUserData = false }

        do {
            let response = try await api.getUser()
            let user = response.data
            self.accountFlowViewModel.user = user
        } catch {
            errorMessage = "Failed to load user data. Please try again."
            print("Error loading user data: \(error)")
        }
    }

    func logout() async {
        guard !isLoggingOut else { return }
        isLoggingOut = true
        defer { isLoggingOut = false }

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
}
