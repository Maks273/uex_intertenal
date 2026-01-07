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
        performLogout()
    }
    
    private func performLogout() {
        // Clear all keychain data
        _ = KeychainWrapper.standard.removeAllKeys()
        
        // Clear UserDefaults (if any user data is stored there)
        if let bundleID = Bundle.main.bundleIdentifier {
            UserDefaults.standard.removePersistentDomain(forName: bundleID)
        }
        
        // Clear notification badge count
        UNUserNotificationCenter.current().removeAllDeliveredNotifications()
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        DispatchQueue.main.async {
            UIApplication.shared.applicationIconBadgeNumber = 0
        }
    }
}
