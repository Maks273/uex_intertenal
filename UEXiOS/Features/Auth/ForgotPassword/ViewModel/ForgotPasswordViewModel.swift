//
//  ForgotPasswordViewModel.swift
//  UEXiOS
//
//  Created by Maks Paidych on 24.11.2025.
//

import Foundation
import Combine

@MainActor class ForgotPasswordViewModel: ObservableObject {
    @Published var email: String = ""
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
    
    let api: APIManagerProtocol
    
    init(api: APIManagerProtocol) {
        self.api = api
    }
    
    func sendResetEmail() async -> Bool {
        loadingState = .loading
        errorMessage = nil
        do {
            _ = try await api.resetPassword(email: email)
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
}
