//
//  TwoFactorSetupViewModel.swift
//  UEXiOS
//
//  Created by Maks Paidych on 05.02.2026.
//

import Combine
import Foundation


@MainActor
final class TwoFactorSetupViewModel: ObservableObject {
    private let api: APIManagerProtocol
    let accountViewModel: AccountFlowViewModel
    let canDismiss: Bool

    @Published private(set) var secret: String?
    @Published private(set) var qrText: String?
    @Published private(set) var isLoading: Bool = false
    @Published var errorMessage: String?

    init(api: APIManagerProtocol = APIManager(), accountViewModel: AccountFlowViewModel, canDismiss: Bool = true) {
        self.api = api
        self.accountViewModel = accountViewModel
        self.canDismiss = canDismiss
    }

    func loadSecret() async {
        guard !isLoading else { return }
        guard secret == nil else { return }
        isLoading = true
        defer { isLoading = false }

        do {
            let response = try await api.generateTwoFactorSecret()
            let serverSecret = response.data.secret
            secret = serverSecret

            // Backend often returns only `secret`. Build a proper otpauth URL so scanners work reliably.
            let email = (accountViewModel.user.email ?? "user").trimmingCharacters(in: .whitespacesAndNewlines)
            let issuer = "UEX"
            if let serverOtpauth = response.data.otpauthUrl, !serverOtpauth.isEmpty {
                qrText = serverOtpauth
            } else if let serverQr = response.data.qrCode, !serverQr.isEmpty {
                qrText = serverQr
            } else if let serverSecret, !serverSecret.isEmpty {
                qrText = Self.buildOtpauthURL(secret: serverSecret, issuer: issuer, accountName: email)
            } else {
                qrText = nil
            }
        } catch {
            let msg = (error as? APIError)?.errorMessage ?? error.localizedDescription
            errorMessage = msg
            ToastManager.shared.show(type: .error, message: msg)
        }
    }

    /// Call from 2FA screen when user confirms logout (API + keychain; post .forceLogout to switch window).
    func performLogout() async {
        _ = try? await api.logout()
        KeychainManager.shared.logout()
    }

    private static func buildOtpauthURL(secret: String, issuer: String, accountName: String) -> String {
        var components = URLComponents()
        components.scheme = "otpauth"
        components.host = "totp"
        let labelRaw = "\(issuer):\(accountName)"
        let label = labelRaw.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? labelRaw
        components.path = "/\(label)"
        components.queryItems = [
            URLQueryItem(name: "secret", value: secret),
            URLQueryItem(name: "issuer", value: issuer)
        ]
        return components.url?.absoluteString ?? "otpauth://totp/\(issuer):\(accountName)?secret=\(secret)&issuer=\(issuer)"
    }
}
