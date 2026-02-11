//
//  PushNotificationManager.swift
//  UEXiOS
//

import Foundation
import UserNotifications
import UIKit

/// Manages push notification permission, device token storage, backend registration/removal, and badge.
final class PushNotificationManager {
    static let shared = PushNotificationManager()

    private let deviceTokenKey = "uex.deviceToken"
    static let deviceTokenDidUpdateNotification = Notification.Name("UEXDeviceTokenDidUpdate")

    private(set) var deviceTokenData: Data? {
        didSet {
            if deviceTokenData != nil {
                NotificationCenter.default.post(name: Self.deviceTokenDidUpdateNotification, object: nil)
            }
        }
    }

    /// Device token as hex string for API (device_token).
    var deviceTokenString: String? {
        guard let data = deviceTokenData else { return nil }
        return data.map { String(format: "%02.2hhx", $0) }.joined()
    }

    private init() {
        // Restore token from UserDefaults if app was restarted (token is re-delivered by system on launch)
        if let hex = UserDefaults.standard.string(forKey: deviceTokenKey), !hex.isEmpty {
            deviceTokenData = hex.hexData
        }
    }

    /// Call from AppDelegate when APNS delivers the device token.
    func setDeviceToken(_ data: Data) {
        deviceTokenData = data
        let hex = data.map { String(format: "%02.2hhx", $0) }.joined()
        UserDefaults.standard.set(hex, forKey: deviceTokenKey)
    }

    /// Request notification permission. Call when user is logged in.
    func requestPermissionIfNeeded() async -> Bool {
        let center = UNUserNotificationCenter.current()
        let settings = await center.notificationSettings()
        switch settings.authorizationStatus {
        case .authorized, .provisional:
            await MainActor.run { UIApplication.shared.registerForRemoteNotifications() }
            return true
        case .denied:
            return false
        case .notDetermined:
            let granted = try? await center.requestAuthorization(options: [.alert, .badge, .sound])
            if granted == true {
                await MainActor.run { UIApplication.shared.registerForRemoteNotifications() }
                return true
            }
            return false
        @unknown default:
            return false
        }
    }

    /// Register current device token with backend. Call when user is logged in and token is available.
    func registerWithBackend(api: APIManagerProtocol) async {
        guard let token = deviceTokenString, !token.isEmpty else { return }
        do {
            _ = try await api.registerDeviceToken(token)
        } catch {
            print("PushNotificationManager: Failed to register device token: \(error.localizedDescription)")
        }
    }

    /// Remove device token from backend. Call on logout.
    func removeFromBackend(api: APIManagerProtocol) async {
        guard let token = deviceTokenString, !token.isEmpty else { return }
        do {
            _ = try await api.removeDeviceToken(token)
        } catch {
            print("PushNotificationManager: Failed to remove device token: \(error.localizedDescription)")
        }
    }

    /// Clear app icon badge. Call when app moves to foreground.
    func clearBadge() {
        UNUserNotificationCenter.current().removeAllDeliveredNotifications()
        DispatchQueue.main.async {
            UIApplication.shared.applicationIconBadgeNumber = 0
        }
    }

    /// Observe when device token becomes available (e.g. after registerForRemoteNotifications).
    func addTokenDidUpdateObserver(using block: @escaping () -> Void) -> NSObjectProtocol {
        NotificationCenter.default.addObserver(
            forName: Self.deviceTokenDidUpdateNotification,
            object: nil,
            queue: .main,
            using: { _ in block() }
        )
    }
}

private extension String {
    var hexData: Data? {
        var data = Data(capacity: count / 2)
        var index = startIndex
        while index < endIndex {
            let next = self.index(index, offsetBy: 2, limitedBy: endIndex) ?? endIndex
            guard let byte = UInt8(self[index..<next], radix: 16) else { return nil }
            data.append(byte)
            index = next
        }
        return data
    }
}
