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
    
    let api: APIManagerProtocol
    
    init(api: APIManagerProtocol) {
        self.api = api
    }
    
    func login() async {
        guard !email.isEmpty else { return }
        guard !password.isEmpty else { return }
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
