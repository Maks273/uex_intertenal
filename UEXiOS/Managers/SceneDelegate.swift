//
//  SceneDelegate.swift
//  UEXiOS
//

import UIKit
import LocalAuthentication

class SceneDelegate: NSObject, UIWindowSceneDelegate {

    var window: UIWindow?
    var blurEffectView: UIVisualEffectView?
    /// So we only run Face ID when returning from background, not on cold start (LoggedInView handles cold start).
    private var didEnterBackground = false
    /// UserDefaults key for Face ID enabled (must match AccountFlowViewModel).
    private static let faceIdEnabledKey = "faceIdEnabled"
    
    
    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        guard (scene as? UIWindowScene) != nil else { return }
    }

    func sceneDidEnterBackground(_ scene: UIScene) {
        didEnterBackground = true
    }

    func sceneWillEnterForeground(_ scene: UIScene) {
        if didEnterBackground {
            didEnterBackground = false
            authenticateIfNeeded()
        }
        UNUserNotificationCenter.current().setBadgeCount(0)
    }

    /// Main Face ID gate when returning from background: blur + prompt. Only when user is logged in and Face ID is enabled. Cold start is handled by LoggedInView.
    private func authenticateIfNeeded() {
        guard KeychainManager.shared.getAccessToken() != nil else { return }
        guard UserDefaults.standard.bool(forKey: Self.faceIdEnabledKey) else { return }
        blurScreen()
        let context = LAContext()
        var error: NSError?
        if context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error) {
            let reason = "We need to unlock your data."
            context.evaluatePolicy(.deviceOwnerAuthentication, localizedReason: reason) { [weak self] success, _ in
                DispatchQueue.main.async {
                    if success {
                        self?.removeBlur()
                    }
                }
            }
        } else {
            removeBlur()
        }
    }
    
    private func blurScreen() {
        removeBlur()
        let blurEffect = UIBlurEffect(style: .dark)
        blurEffectView = UIVisualEffectView(effect: blurEffect)
        if let mainWindow = UIApplication.shared.windows.first(where: { $0.isKeyWindow }) {
            blurEffectView?.frame = mainWindow.bounds
            blurEffectView?.autoresizingMask = [.flexibleWidth, .flexibleHeight]
            mainWindow.addSubview(blurEffectView!)
        }
    }
    
    private func removeBlur() {
        blurEffectView?.removeFromSuperview()
        blurEffectView = nil
    }
}
