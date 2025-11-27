//
//  KeychainManager.swift
//  UEXiOS
//
//  Created by Maks Paidych on 17.03.2025.
//

import Foundation

class KeychainManager {
    static let shared = KeychainManager()
    
    private let ACCESS_TOKEN_KEY = "com.quanta.tech.systems.llc.uex.UEXiOS.token"
    private let REFRESH_TOKEN_KEY = "com.quanta.tech.systems.llc.uex.UEXiOS.refresh.token"
    
    private init() {}
    
    func setAccessToken(_ value: String) {
        KeychainWrapper.standard.set(value, forKey: ACCESS_TOKEN_KEY, withAccessibility: .afterFirstUnlockThisDeviceOnly)
    }
    
    func getAccessToken() -> String? {
        return KeychainWrapper.standard.string(forKey: ACCESS_TOKEN_KEY)
    }
    
    func setRefreshToken(_ value: String) {
        KeychainWrapper.standard.set(value, forKey: REFRESH_TOKEN_KEY, withAccessibility: .afterFirstUnlockThisDeviceOnly)
    }
    
    func getRefreshToken() -> String? {
        return KeychainWrapper.standard.string(forKey: REFRESH_TOKEN_KEY)
    }
    
    func logout() {
//        Task {
//            do {
//                _ = try await API.shared.deleteDeviceToken()
                performLogout()
//            } catch {
//                performLogout()
//            }
//        }
    }
    
    private func performLogout() {
//        AnalyticsManager.shared.logout()
//        UserDefaultsManager.clear()
//        SessionManager.shared.currentUser = nil
        _ = KeychainWrapper.standard.removeAllKeys()
//        DispatchQueue.main.async {
//            NotificationCenter.default.post(name: .didLogOut, object: nil)
//        }
    }
}
