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
    /// E.164 from iPhoneNumberField (e.g. "+12015550123") when valid; set via onE164Change. Use for validation and API.
    @Published var phoneE164: String = ""
    @Published var password: String = ""
    @Published var confirmPassword: String = ""
    @Published var referralCode: String = ""
    @Published var showFirstNameError = false
    @Published var showLastNameError = false
    @Published var showEmailError = false
    @Published var showEmailFormatError = false
    @Published var showPhoneError = false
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

    /// Countries from API (requires auth). Not used on sign-up; iPhoneNumberField uses its own list. Load via loadCountries() when logged in (e.g. account screens).
    @Published private(set) var availableCountries: [CountryResponse] = []
    @Published var selectedPhoneCountry: CountryResponse?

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

        let phoneRaw = phoneNumber.trimmingCharacters(in: .whitespacesAndNewlines)
        let phoneValid = phoneE164.trimmingCharacters(in: .whitespacesAndNewlines)
        if phoneRaw.isEmpty {
            showPhoneError = true
            hasError = true
            ToastManager.shared.show(type: .error, message: "Phone number is required")
        } else if phoneValid.isEmpty {
            showPhoneError = true
            hasError = true
            ToastManager.shared.show(type: .error, message: "Please enter a valid phone number")
        }

        return !hasError
    }

    /// Resolves default country id from E.164 (e.g. "+12015550123") by matching phone code prefix.
    private func countryIdFromE164(_ e164: String) -> String? {
        guard e164.hasPrefix("+"), e164.count > 1 else { return nil }
        let digits = e164.dropFirst()
        let sorted = availableCountries.sorted { (c1, c2) in
            let s1 = "\(c1.phoneCode ?? 0)"
            let s2 = "\(c2.phoneCode ?? 0)"
            return s1.count > s2.count
        }
        for country in sorted {
            let code = "\(country.phoneCode ?? 0)"
            if !code.isEmpty, digits.hasPrefix(code) {
                return "\(country.id)"
            }
        }
        return nil
    }

    func loadCountries() async {
        do {
            let response = try await api.getCountries()
            let list = response.data
            availableCountries = list.sorted { (c1, c2) in
                (c1.name ?? "").localizedCaseInsensitiveCompare(c2.name ?? "") == .orderedAscending
            }
            if selectedPhoneCountry == nil, let us = list.first(where: { $0.shortName == "US" }) {
                selectedPhoneCountry = us
            }
        } catch {
            availableCountries = []
        }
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

        // Use phoneE164 (E.164 from iPhoneNumberField when valid). On sign-up we don't call loadCountries(), so defaultCountry may be nil; backend can derive from E.164 if needed.
        let cleanedPhone = phoneE164.trimmingCharacters(in: .whitespacesAndNewlines)
        let phoneValue: String? = cleanedPhone.isEmpty ? nil : cleanedPhone
        let defaultCountryValue: String? = countryIdFromE164(cleanedPhone) ?? selectedPhoneCountry.map { "\($0.id)" }
        let cleanedReferral = referralCode.trimmingCharacters(in: .whitespacesAndNewlines)
        let referralValue = cleanedReferral.isEmpty ? nil : cleanedReferral
        let request = RegistrationRequest(
            firstName: firstName,
            lastName: lastName,
            email: email,
            password: password,
            passwordConfirmation: confirmPassword,
            defaultCountry: defaultCountryValue,
            carrierCode: nil,
            formattedPhone: phoneValue,
            phone: phoneValue?.replacingOccurrences(of: "+\(selectedPhoneCountry?.phoneCode ?? 1)", with: ""),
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
