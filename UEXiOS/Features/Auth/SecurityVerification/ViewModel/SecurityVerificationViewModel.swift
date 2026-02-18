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
    @Published var codes: [String] = Array(repeating: "", count: 6)
    @Published var isFirstResponders: [Bool] = [true, false, false, false, false, false]
    @Published var rememberDevice = false
    @Published private(set) var loadingState: LoadingState = .idle
    @Published var shouldNavigateToSignIn = false
    @Published var shouldNavigateToDashboard = false
    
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
    
    let api: APIManagerProtocol
    private let pendingToken: String
    
    init(api: APIManagerProtocol, pendingToken: String) {
        self.api = api
        self.pendingToken = pendingToken
    }
    
    var code: String {
        codes.joined()
    }
    
    /// Updates `codes` from a single string (e.g. from OTPCodeFieldView paste or typing).
    func setCode(_ string: String) {
        let filtered = String(string.filter { $0.isNumber }.prefix(6))
        codes = (0..<6).map { i in
            guard i < filtered.count else { return "" }
            let idx = filtered.index(filtered.startIndex, offsetBy: i)
            return String(filtered[idx])
        }
    }
    
    func changeFirstResponder(_ idx: Int) {
        for i in 0..<isFirstResponders.count {
            isFirstResponders[i] = (i == idx)
        }
    }
    
    func hideKeyboard() {
        for i in 0..<isFirstResponders.count {
            isFirstResponders[i] = false
        }
    }
    
    func verifyCode() async -> Bool {
        guard code.count == 6 else {
            ToastManager.shared.show(type: .warning, message: "Please enter the 6-digit verification code")
            return false
        }
        
        loadingState = .loading
        
        do {
            let request = TwoFactorVerifyRequest(
                token: pendingToken,
                oneTimePassword: code
            )
            _ = try await api.verifyTwoFactorCode(request)
            KeychainManager.shared.setAccessToken(pendingToken)
            UserDefaults.standard.set(false, forKey: Self.pendingTwoFactorKey)
            
            ToastManager.shared.show(type: .success, message: "Two-factor authentication verified successfully!")
            
            shouldNavigateToDashboard = true
            loadingState = .success
            return true
        } catch {
            handle(error: error)
            return false
        }
    }

    private func handle(error: Error) {
        let message: String
        if let apiError = error as? APIError {
            message = apiError.errorMessage
        } else {
            message = error.localizedDescription.isEmpty ?
                "An error occurred. Please try again." :
                error.localizedDescription
        }
        
        ToastManager.shared.show(type: .error, message: message)
        loadingState = .failure
    }

    func cancelVerification() {
        UserDefaults.standard.set(false, forKey: Self.pendingTwoFactorKey)
        KeychainManager.shared.logout()
        
        ToastManager.shared.show(type: .info, message: "Verification cancelled")
        
        shouldNavigateToSignIn = true
    }
    
    func handleCodeEntry(at index: Int, value: String) {
        if value.count > 1 {
            codes[index] = String(value.prefix(1))
        }
        
        if !value.isEmpty && index < codes.count - 1 {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { [weak self] in
                self?.changeFirstResponder(index + 1)
            }
        }
        
        if value.isEmpty && index > 0 {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { [weak self] in
                self?.changeFirstResponder(index - 1)
            }
        }
    }
}
