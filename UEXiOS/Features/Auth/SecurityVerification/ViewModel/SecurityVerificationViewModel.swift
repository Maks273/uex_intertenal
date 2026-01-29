//
//  SecurityVerificationViewModel.swift
//  UEXiOS
//
//  Created by Maks Paidych on 24.11.2025.
//

import Foundation
import Combine

@MainActor class SecurityVerificationViewModel: ObservableObject {
    static let pendingTwoFactorKey = "pendingTwoFactorVerification"
    private static let browserFingerprintKey = "browserFingerprint"
    @Published var codes: [String] = Array(repeating: "", count: 6)
    @Published var isFirstResponders: [Bool] = [true, false, false, false, false, false]
    @Published var rememberDevice = false
    @Published private(set) var loadingState: LoadingState = .idle
    @Published var errorMessage: String?
    @Published var showErrorAlert = false
    @Published var shouldNavigateToSignIn = false
    @Published var shouldNavigateToDashboard = false

    let api: APIManagerProtocol
    private let pendingToken: String
    
    init(api: APIManagerProtocol, pendingToken: String) {
        self.api = api
        self.pendingToken = pendingToken
    }
    
    func changeFirstResponder(_ idx: Int) {
        for i in 0..<isFirstResponders.count {
            if i != idx {
                isFirstResponders[i] = false
            } else {
                isFirstResponders[i] = true
            }
        }
    }

    var code: String {
        codes.joined()
    }

    func verifyCode() async -> Bool {
        guard code.count == 6 else { return false }
        loadingState = .loading
        errorMessage = nil
        do {
            let request = TwoFactorVerificationRequest(
                token: pendingToken,
                oneTimePassword: code,
                twoStepVerificationType: "google_authenticator",
                rememberOtp: rememberDevice,
                browserFingerprint: Self.browserFingerprint
            )
            _ = try await api.enableTwoFactor(request)
            KeychainManager.shared.setAccessToken(pendingToken)
            UserDefaults.standard.set(false, forKey: Self.pendingTwoFactorKey)
            shouldNavigateToDashboard = true
            loadingState = .success
            return true
        } catch {
            handle(error: error)
            return false
        }
    }

    private func handle(error: Error) {
        if let apiError = error as? APIError {
            errorMessage = apiError.errorMessage
        } else {
            errorMessage = error.localizedDescription.isEmpty ? "An error occurred. Please try again." : error.localizedDescription
        }
        loadingState = .failure
    }

    func cancelVerification() {
        UserDefaults.standard.set(false, forKey: Self.pendingTwoFactorKey)
        KeychainManager.shared.logout()
        shouldNavigateToSignIn = true
    }

    private static var browserFingerprint: String {
        if let value = UserDefaults.standard.string(forKey: browserFingerprintKey) {
            return value
        }
        let value = UUID().uuidString.replacingOccurrences(of: "-", with: "").lowercased()
        UserDefaults.standard.set(value, forKey: browserFingerprintKey)
        return value
    }
}
