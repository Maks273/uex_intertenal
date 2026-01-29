//
//  WindowManager.swift
//  UEXiOS
//
//  Created by Maks Paidych on 27.11.2025.
//

import SwiftUI
import Combine

final class WindowManager: ObservableObject {
    @Published var currentWindow: Window = .launch
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        let pendingTwoFactor = UserDefaults.standard.bool(forKey: SecurityVerificationViewModel.pendingTwoFactorKey)
        if pendingTwoFactor {
            KeychainManager.shared.logout()
        }
        self.currentWindow = KeychainManager.shared.getAccessToken() == nil ? .launch : .main
        
        // Observe force logout notification (when token expires)
        NotificationCenter.default.publisher(for: .forceLogout)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.currentWindow = .launch
            }
            .store(in: &cancellables)
    }

}
