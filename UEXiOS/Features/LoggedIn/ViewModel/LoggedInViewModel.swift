//
//  LoggedInViewModel.swift
//  UEXiOS
//
//  Created by Maks Paidych on 01.12.2025.
//

import Combine
import Foundation

@MainActor class LoggedInViewModel: ObservableObject {
    @Published var currentScreen: SideMenuRowType = .dashboard
    @Published private(set) var notificationsCount: Int = 0
    @Published private(set) var shouldLogout: Bool = false
    @Published private(set) var isLoggingOut: Bool = false
    
    let api: APIManagerProtocol
    let windowManager: WindowManager
    
    init(api: APIManagerProtocol, windowManager: WindowManager) {
        self.api = api
        self.windowManager = windowManager
    }
    
    func logout() async {
        // Prevent multiple simultaneous logout calls
        guard !isLoggingOut else { return }
        isLoggingOut = true
        
        defer {
            isLoggingOut = false
        }
        
        do {
            _ = try await api.logout()
            // Clear local storage
            KeychainManager.shared.logout()
            // Clear notifications count
            notificationsCount = 0
            // Navigate to login
            windowManager.currentWindow = .launch
            shouldLogout = true
        } catch {
            // Even if API call fails, perform local logout
            KeychainManager.shared.logout()
            notificationsCount = 0
            windowManager.currentWindow = .launch
            shouldLogout = true
        }
    }
}
