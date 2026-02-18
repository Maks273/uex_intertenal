//
//  LoginViewModel.swift
//  UEXiOS
//
//  Created by Maks Paidych on 24.11.2025.
//

import Foundation
import Combine

@MainActor class LoginViewModel: ObservableObject {
    @Published var email: String = ""
    @Published var password: String = ""
    @Published private(set) var loadingState: LoadingState = .idle
    @Published var errorMessage: String? {
        didSet {
            if let errorMessage = errorMessage, !errorMessage.isEmpty {
                ToastManager.shared.show(type: .error, message: errorMessage)
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    self.errorMessage = nil
                }
            }
        }
    }
    @Published var showEmailError = false
    @Published var showEmailFormatError = false
    @Published var showPasswordError = false
    @Published var requiresTwoFactor = false
    @Published var pendingToken: String?
    
    let api: APIManagerProtocol
    
    init(api: APIManagerProtocol, prefilledEmail: String? = nil, prefilledPassword: String? = nil) {
        self.api = api
        self.email = prefilledEmail ?? ""
        self.password = prefilledPassword ?? ""
    }
    
    func login() async {
        guard !email.isEmpty else {
            showEmailError = true
            return
        }
        
        guard email.isValidEmail() else {
            showEmailFormatError = true
            return
        }
        
        guard !password.isEmpty else {
            showPasswordError = true
            return
        }
        
        loadingState = .loading
        errorMessage = nil
        requiresTwoFactor = false
        pendingToken = nil
        do {
            let response = try await api.login(LoginRequest(email: email, password: password))
            let user = try? await api.fetchUserData(token: response.data.token)
            let is2faEnabled = user?.profile?.is2faEnabled
            let requiresTwoFactor = is2faEnabled
                ?? response.data.twoFactorRequired
                ?? response.data.twoFactorEnabled
                ?? tokenRequiresTwoFactor(response.data.token)
            if requiresTwoFactor == true {
                self.requiresTwoFactor = true
                pendingToken = response.data.token
                if let refresh = response.data.refreshToken, !refresh.isEmpty {
                    KeychainManager.shared.setRefreshToken(refresh)
                }
                loadingState = .success
            } else {
                KeychainManager.shared.setAccessToken(response.data.token)
                if let refresh = response.data.refreshToken, !refresh.isEmpty {
                    KeychainManager.shared.setRefreshToken(refresh)
                }
                loadingState = .success
            }
        } catch {
            if let apiError = error as? APIError {
                errorMessage = apiError.errorMessage
            } else {
                errorMessage = error.localizedDescription.isEmpty ? "An error occurred. Please try again." : error.localizedDescription
            }
            loadingState = .failure
        }
    }

    private func tokenRequiresTwoFactor(_ token: String) -> Bool? {
        let segments = token.split(separator: ".")
        guard segments.count >= 2 else { return nil }
        let payload = String(segments[1])
        guard let payloadData = decodeJWTBase64URL(payload) else { return nil }
        guard let json = try? JSONSerialization.jsonObject(with: payloadData) as? [String: Any] else {
            return nil
        }
        let keys = [
            "two_factor_enabled",
            "twoFactorEnabled",
            "is_two_factor_enabled",
            "two_factor_required",
            "twoFactorRequired",
            "is_two_factor_required",
            "2fa_enabled",
            "2fa_required",
            "otp_enabled",
            "otp_required"
        ]
        for key in keys {
            if let value = json[key] as? Bool {
                return value
            }
            if let value = json[key] as? Int {
                return value == 1
            }
            if let value = json[key] as? String {
                if value == "1" || value.lowercased() == "true" {
                    return true
                }
                if value == "0" || value.lowercased() == "false" {
                    return false
                }
            }
        }
        return nil
    }

    private func decodeJWTBase64URL(_ value: String) -> Data? {
        var base64 = value.replacingOccurrences(of: "-", with: "+")
            .replacingOccurrences(of: "_", with: "/")
        let paddingLength = 4 - (base64.count % 4)
        if paddingLength < 4 {
            base64 += String(repeating: "=", count: paddingLength)
        }
        return Data(base64Encoded: base64)
    }
}
