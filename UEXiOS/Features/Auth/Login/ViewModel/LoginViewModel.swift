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
    @Published var errorMessage: String?
    @Published var showEmailError = false
    @Published var showEmailFormatError = false
    @Published var showPasswordError = false
    @Published var showErrorAlert = false
    
    let api: APIManagerProtocol
    
    init(api: APIManagerProtocol) {
        self.api = api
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
        do {
            let response = try await api.login(LoginRequest(email: email, password: password))
            KeychainManager.shared.setAccessToken(response.data.token)
            loadingState = .success
        } catch {
            if let apiError = error as? APIError {
                errorMessage = apiError.errorMessage
            } else {
                errorMessage = error.localizedDescription.isEmpty ? "An error occurred. Please try again." : error.localizedDescription
            }
            loadingState = .failure
        }
    }
}
