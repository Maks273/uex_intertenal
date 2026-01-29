//
//  SignUpViewModel.swift
//  UEXiOS
//
//  Created by Maks Paidych on 24.11.2025.
//

import Foundation
import Combine

@MainActor class SignUpViewModel: ObservableObject {
    @Published var firstName: String = ""
    @Published var lastName: String = ""
    @Published var email: String = ""
    @Published var phoneNumber: String = ""
    @Published var password: String = ""
    @Published var confirmPassword: String = ""
    @Published var showFirstNameError = false
    @Published var showLastNameError = false
    @Published var showEmailError = false
    @Published var showEmailFormatError = false
    @Published var showPasswordError = false
    @Published var showConfirmPasswordError = false
    @Published var showConfirmPasswordMismatchError = false
    @Published var isTermsAccepted = false
    @Published private(set) var loadingState: LoadingState = .idle
    @Published var errorMessage: String?
    @Published var showErrorAlert = false
    @Published var successMessage: String?
    @Published var showSuccessAlert = false
    @Published var timeoutMessage: String?
    @Published var showTimeoutAlert = false
    let api: APIManagerProtocol
    
    init(api: APIManagerProtocol) {
        self.api = api
    }

    func validateStep1() -> Bool {
        var hasError = false
        
        if firstName.isEmpty {
            showFirstNameError = true
            hasError = true
        }
        
        if lastName.isEmpty {
            showLastNameError = true
            hasError = true
        }
        
        if email.isEmpty {
            showEmailError = true
            hasError = true
        } else if !email.isValidEmail() {
            showEmailFormatError = true
            hasError = true
        }
        
        return !hasError
    }

    func validateStep2() -> Bool {
        var hasError = false
        showConfirmPasswordMismatchError = false
        
        if password.isEmpty {
            showPasswordError = true
            hasError = true
        }
        
        if confirmPassword.isEmpty {
            showConfirmPasswordError = true
            hasError = true
        } else if confirmPassword != password {
            showConfirmPasswordMismatchError = true
            hasError = true
        }
        
        return !hasError
    }

    func canSubmitStep2() -> Bool {
        guard isTermsAccepted else { return false }
        return validateStep2()
    }

    func clearPasswordMismatchError() {
        showConfirmPasswordMismatchError = false
    }


    func register() async -> Bool {
        loadingState = .loading
        errorMessage = nil
        successMessage = nil
        timeoutMessage = nil
        let cleanedPhone = phoneNumber.trimmingCharacters(in: .whitespacesAndNewlines)
        let phoneValue = cleanedPhone.isEmpty ? nil : cleanedPhone
        let request = RegistrationRequest(
            firstName: firstName,
            lastName: lastName,
            email: email,
            password: password,
            passwordConfirmation: confirmPassword,
            defaultCountry: nil,
            carrierCode: nil,
            formattedPhone: phoneValue,
            phone: phoneValue,
            type: "user"
        )
        do {
            let response = try await api.register(request)
            successMessage = response.response.records.success
            loadingState = .success
            return true
        } catch {
            if handleRegistrationSpecialCases(error) {
                return false
            }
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

    private func handleRegistrationSpecialCases(_ error: Error) -> Bool {
        if let urlError = error as? URLError, urlError.code == .timedOut {
            timeoutMessage = "Request timed out. If you received a confirmation email, please sign in."
            loadingState = .failure
            return true
        }
        
        if let apiError = error as? APIError,
           case let .badResponse(statusCode, _) = apiError,
           statusCode == 422,
           apiError.errorMessage.contains("Email has already been taken") {
            successMessage = "Email already registered. Please sign in."
            loadingState = .failure
            return true
        }
        
        return false
    }

    func handleSuccessAlert() {
        showSuccessAlert = successMessage != nil
    }

    func handleTimeoutAlert() {
        showTimeoutAlert = timeoutMessage != nil
    }

}
