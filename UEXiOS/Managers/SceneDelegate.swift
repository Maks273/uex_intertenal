//
//  SceneDelegate.swift
//  UEXiOS
//

import UIKit
import LocalAuthentication

/// Handles scene lifecycle: badge clear; blur + Face ID when returning from background (Binance-style).
/// Cold start (kill → open) Face ID is handled in SwiftUI (LoggedInView onAppear).
class SceneDelegate: NSObject, UIWindowSceneDelegate {

    var window: UIWindow?
    private var blurEffectView: UIVisualEffectView?

    /// True after scene went to background, so we run blur + Face ID only when returning (not on cold start).
    private static var didEnterBackground = false

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        guard scene is UIWindowScene else { return }
    }

    func sceneDidEnterBackground(_ scene: UIScene) {
        Self.didEnterBackground = true
    }

    func sceneWillEnterForeground(_ scene: UIScene) {
        PushNotificationManager.shared.clearBadge()
        if Self.didEnterBackground {
            Self.didEnterBackground = false
            authenticateWithBlurIfNeeded(scene: scene)
        }
    }

    /// Blur screen and run Face ID when user is logged in and Face ID is enabled. Only called when returning from background.
    private func authenticateWithBlurIfNeeded(scene: UIScene) {
        guard KeychainManager.shared.getAccessToken() != nil else { return }
        let isFaceIdEnabled = UserDefaults.standard.object(forKey: "faceIdEnabled") as? Bool ?? false
        guard isFaceIdEnabled else { return }

        let targetWindow: UIWindow? = {
            if let ws = scene as? UIWindowScene {
                return ws.windows.first(where: { $0.isKeyWindow }) ?? ws.windows.first
            }
            return nil
        }() ?? keyWindowFromApp()

        guard let targetWindow else { return }

        blurScreen(in: targetWindow)

        let context = LAContext()
        var error: NSError?
        guard context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error) else {
            removeBlur()
            return
        }

        let reason = NSLocalizedString("Unlock", comment: "Face ID reason")
        context.evaluatePolicy(.deviceOwnerAuthentication, localizedReason: reason) { [weak self] success, _ in
            DispatchQueue.main.async {
                if success {
                    self?.removeBlur()
                }
            }
        }
    }

    private func blurScreen(in window: UIWindow) {
        removeBlur()
        let blurEffect = UIBlurEffect(style: .dark)
        blurEffectView = UIVisualEffectView(effect: blurEffect)
        blurEffectView?.frame = window.bounds
        blurEffectView?.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        if let blur = blurEffectView {
            window.addSubview(blur)
        }
    }

    private func removeBlur() {
        blurEffectView?.removeFromSuperview()
        blurEffectView = nil
    }

    private func keyWindowFromApp() -> UIWindow? {
        for s in UIApplication.shared.connectedScenes {
            guard let ws = s as? UIWindowScene else { continue }
            if let w = ws.windows.first(where: { $0.isKeyWindow }) ?? ws.windows.first {
                return w
            }
        }
        return nil
    }
}
