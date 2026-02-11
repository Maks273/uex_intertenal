//
//  KeychainManager.swift
//  UEXiOS
//
//  Created by Maks Paidych on 17.03.2025.
//

import Foundation
import UserNotifications
import UIKit

class KeychainManager {
    static let shared = KeychainManager()
    
    /// UserDefaults key that ties keychain to current app install. Cleared on app delete; keychain may persist.
    private let keychainBoundToInstallKey = "uex.keychainBoundToInstall"
    
    private var accessTokenKey: String { "\(BundleID.current).token" }
    private var refreshTokenKey: String { "\(BundleID.current).refresh.token" }
    
    private init() {}
    
    func setAccessToken(_ value: String) {
        KeychainWrapper.standard.set(value, forKey: accessTokenKey, withAccessibility: .afterFirstUnlockThisDeviceOnly)
        UserDefaults.standard.set(true, forKey: keychainBoundToInstallKey)
    }
    
    func getAccessToken() -> String? {
        let token = KeychainWrapper.standard.string(forKey: accessTokenKey)
        if token != nil && UserDefaults.standard.object(forKey: keychainBoundToInstallKey) == nil {
            performLogout()
            return nil
        }
        return token
    }
    
    func setRefreshToken(_ value: String) {
        KeychainWrapper.standard.set(value, forKey: refreshTokenKey, withAccessibility: .afterFirstUnlockThisDeviceOnly)
        UserDefaults.standard.set(true, forKey: keychainBoundToInstallKey)
    }
    
    func getRefreshToken() -> String? {
        let token = KeychainWrapper.standard.string(forKey: refreshTokenKey)
        if token != nil && UserDefaults.standard.object(forKey: keychainBoundToInstallKey) == nil {
            performLogout()
            return nil
        }
        return token
    }
    
    func logout() {
        performLogout()
    }
    
    private func performLogout() {
        // Clear all keychain data
        _ = KeychainWrapper.standard.removeAllKeys()
        
        // Clear UserDefaults (if any user data is stored there)
        UserDefaults.standard.removePersistentDomain(forName: BundleID.current)
        
        // Clear notification badge count
        UNUserNotificationCenter.current().removeAllDeliveredNotifications()
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        DispatchQueue.main.async {
            UIApplication.shared.applicationIconBadgeNumber = 0
        }
    }
}
