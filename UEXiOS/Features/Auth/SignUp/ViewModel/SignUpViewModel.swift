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
    @Published var referralCode: String = ""
    @Published var showFirstNameError = false
    @Published var showLastNameError = false
    @Published var showEmailError = false
    @Published var showEmailFormatError = false
    @Published var showPasswordError = false
    @Published var showConfirmPasswordError = false
    @Published var showConfirmPasswordMismatchError = false
    @Published var isTermsAccepted = false
    @Published private(set) var loadingState: LoadingState = .idle
    @Published var lastRegistrationErrorMessage: String?
    /// True when we saved a token (from registration response or login); view should go to .loading or 2FA.
    @Published var registrationDidLogIn = false
    /// When true after successful registration, view should navigate to 2FA verification (same as login).
    @Published var registrationRequiresTwoFactor = false
    @Published var registrationPendingToken: String?

    private var _errorMessage: String?
    private var _successMessage: String?
    private var _timeoutMessage: String?
    
    let api: APIManagerProtocol
    
    init(api: APIManagerProtocol) {
        self.api = api
    }

    func validateStep1() -> Bool {
        var hasError = false

        // Normalize name inputs once to ensure consistent rule across the app.
        firstName = firstName.trimmingCharacters(in: .whitespacesAndNewlines).ensuringLeadingCapitalLetter()
        lastName = lastName.trimmingCharacters(in: .whitespacesAndNewlines).ensuringLeadingCapitalLetter()
        
        if firstName.isEmpty {
            showFirstNameError = true
            hasError = true
            ToastManager.shared.show(
                type: .error,
                message: "First name is required"
            )
        } else if !firstName.startsWithCapitalLetter {
            showFirstNameError = true
            hasError = true
            ToastManager.shared.show(type: .error, message: "First name must start with a capital letter")
        }
        
        if lastName.isEmpty {
            showLastNameError = true
            hasError = true
            ToastManager.shared.show(
                type: .error,
                message: "Last name is required"
            )
        } else if !lastName.startsWithCapitalLetter {
            showLastNameError = true
            hasError = true
            ToastManager.shared.show(type: .error, message: "Last name must start with a capital letter")
        }
        
        if email.isEmpty {
            showEmailError = true
            hasError = true
            ToastManager.shared.show(
                type: .error,
                message: "Email is required"
            )
        } else if !email.isValidEmail() {
            showEmailFormatError = true
            hasError = true
            ToastManager.shared.show(
                type: .error,
                message: "Please enter a valid email address"
            )
        }
        
        return !hasError
    }

    func validateStep2() -> Bool {
        var hasError = false
        showConfirmPasswordMismatchError = false
        
        if password.isEmpty {
            showPasswordError = true
            hasError = true
            ToastManager.shared.show(
                type: .error,
                message: "Password is required"
            )
        }
        
        if confirmPassword.isEmpty {
            showConfirmPasswordError = true
            hasError = true
            ToastManager.shared.show(
                type: .error,
                message: "Please confirm your password"
            )
        } else if confirmPassword != password {
            showConfirmPasswordMismatchError = true
            hasError = true
            ToastManager.shared.show(
                type: .error,
                message: "Passwords do not match"
            )
        }
        
        return !hasError
    }

    func canSubmitStep2() -> Bool {
        guard isTermsAccepted else {
            ToastManager.shared.show(
                type: .warning,
                message: "Please accept the terms and conditions"
            )
            return false
        }
        return validateStep2()
    }

    func clearPasswordMismatchError() {
        showConfirmPasswordMismatchError = false
    }

    func register() async -> Bool {
        lastRegistrationErrorMessage = nil
        loadingState = .loading
        
        // Ensure we always send normalized names to backend.
        firstName = firstName.trimmingCharacters(in: .whitespacesAndNewlines).ensuringLeadingCapitalLetter()
        lastName = lastName.trimmingCharacters(in: .whitespacesAndNewlines).ensuringLeadingCapitalLetter()

        let cleanedPhone = phoneNumber.trimmingCharacters(in: .whitespacesAndNewlines)
        let phoneValue = cleanedPhone.isEmpty ? nil : cleanedPhone
        let cleanedReferral = referralCode.trimmingCharacters(in: .whitespacesAndNewlines)
        let referralValue = cleanedReferral.isEmpty ? nil : cleanedReferral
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
            type: "user",
            code: referralValue
        )
        
        do {
            let response = try await api.register(request)
            
            ToastManager.shared.show(
                type: .success,
                message: response.response.records.success
            )

            var token: String?
            var refreshToken: String?
            if let t = response.response.records.token, !t.isEmpty {
                token = t
                refreshToken = response.response.records.refreshToken
            }
            if token == nil {
                do {
                    let loginResponse = try await api.login(LoginRequest(email: email, password: password))
                    token = loginResponse.data.token
                    refreshToken = loginResponse.data.refreshToken
                } catch _ {
                    token = nil
                }
            }
            guard let token else {
                loadingState = .success
                return true
            }
            KeychainManager.shared.setAccessToken(token)
            if let refresh = refreshToken, !refresh.isEmpty {
                KeychainManager.shared.setRefreshToken(refresh)
            }
            let user = try? await api.fetchUserData(token: token)
            let is2faEnabled = user?.profile?.is2faEnabled ?? false
            registrationDidLogIn = true
            if is2faEnabled {
                registrationRequiresTwoFactor = true
                registrationPendingToken = token
            }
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
        let message: String
        if let apiError = error as? APIError {
            message = apiError.errorMessage
        } else {
            message = error.localizedDescription.isEmpty ?
                "An error occurred. Please try again." :
                error.localizedDescription
        }
        lastRegistrationErrorMessage = message
        loadingState = .failure
    }

    private func handleRegistrationSpecialCases(_ error: Error) -> Bool {
        if let urlError = error as? URLError, urlError.code == .timedOut {
            lastRegistrationErrorMessage = "Request timed out. If you received a confirmation email, please sign in."
            loadingState = .failure
            return true
        }
        return false
    }
}
