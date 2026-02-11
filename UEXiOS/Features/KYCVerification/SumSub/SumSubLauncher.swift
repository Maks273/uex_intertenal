//
//  SumSubLauncher.swift
//  UEXiOS
//
//

import UIKit
import IdensicMobileSDK

@MainActor
final class SumSubLauncher {
    private let api: APIManagerProtocol

    init(api: APIManagerProtocol) {
        self.api = api
    }

    /// Presents SumSub SDK from the top-most view controller. Call from main thread.
    /// - Parameter onDismiss: Called when the SDK is dismissed (user completed, cancelled, or closed).
    func launch(onDismiss: (() -> Void)? = nil) async {
        guard let presenter = Self.topViewController() else {
            ToastManager.shared.show(type: .error, message: "Could not present verification.")
            return
        }

        let initialToken: String
        do {
            let response = try await api.getSumSubAccessToken()
            let token = response.data.token
            guard !token.isEmpty else {
                ToastManager.shared.show(type: .error, message: "Failed to get verification token.")
                return
            }
            initialToken = token
        } catch {
            let message = (error as? APIError)?.errorMessage ?? error.localizedDescription
            ToastManager.shared.show(type: .error, message: message)
            return
        }

        let sdk = SNSMobileSDK(accessToken: initialToken)
        sdk.tokenExpirationHandler { [weak self] onComplete in
            guard let self else {
                onComplete(nil)
                return
            }
            Task { @MainActor in
                do {
                    let response = try await self.api.getSumSubAccessToken()
                    let token = response.data.token
                    onComplete(token.isEmpty == false ? token : nil)
                } catch {
                    let message = (error as? APIError)?.errorMessage ?? error.localizedDescription
                    ToastManager.shared.show(type: .error, message: message)
                    onComplete(nil)
                }
            }
        }

        if let onDismiss {
            sdk.onDidDismiss { _ in
                Task { @MainActor in
                    onDismiss()
                }
            }
        }

        if !sdk.isReady {
            ToastManager.shared.show(type: .error, message: "Verification failed to initialize.")
            return
        }

        sdk.present(from: presenter)
    }

    /// Returns the top-most view controller for presenting modal flows.
    static func topViewController() -> UIViewController? {
        let scene = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first { $0.activationState == .foregroundActive }
        let window = scene?.windows.first { $0.isKeyWindow }
        var vc = window?.rootViewController
        while let presented = vc?.presentedViewController {
            vc = presented
        }
        return vc
    }
}
