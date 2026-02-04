//
//  AccountSecurityViewModels.swift
//  UEXiOS
//
//  Created by Maks Paidych on 2026-01-30.
//

import Combine
import Foundation

enum TwoFactorMethod: String, CaseIterable, Identifiable {
    case disabled
    case googleAuthenticator

    var id: String { rawValue }

    var title: String {
        switch self {
        case .disabled:
            return "Disabled"
        case .googleAuthenticator:
            return "by Google Authenticator"
        }
    }
}

@MainActor
final class TwoFactorSettingsViewModel: ObservableObject {
    let api: APIManagerProtocol
    let accountViewModel: AccountFlowViewModel
    @Published var selectedMethod: TwoFactorMethod
    @Published var requireTransactions: Bool
    @Published var isMethodSheetPresented: Bool

    init(
        api: APIManagerProtocol = APIManager(),
        accountViewModel: AccountFlowViewModel,
        selectedMethod: TwoFactorMethod = .disabled,
        requireTransactions: Bool = false,
        isMethodSheetPresented: Bool = false
    ) {
        self.api = api
        self.accountViewModel = accountViewModel
        self.selectedMethod = selectedMethod
        self.requireTransactions = requireTransactions
        self.isMethodSheetPresented = isMethodSheetPresented
    }
}

@MainActor
final class ChangeEmailViewModel: ObservableObject {
    @Published var oldEmail: String
    @Published var newEmail: String

    init(oldEmail: String = "", newEmail: String = "") {
        self.oldEmail = oldEmail
        self.newEmail = newEmail
    }
}

@MainActor
final class ChangePasswordViewModel: ObservableObject {
    private let api: APIManagerProtocol
    @Published var oldPassword: String
    @Published var newPassword: String
    @Published var confirmPassword: String
    @Published var oneTimePassword: String
    @Published var isSaving: Bool
    @Published var errorMessage: String?

    init(
        api: APIManagerProtocol = APIManager(),
        oldPassword: String = "",
        newPassword: String = "",
        confirmPassword: String = "",
        oneTimePassword: String = ""
    ) {
        self.api = api
        self.oldPassword = oldPassword
        self.newPassword = newPassword
        self.confirmPassword = confirmPassword
        self.oneTimePassword = oneTimePassword
        self.isSaving = false
    }

    func submit() async -> Bool {
        guard !isSaving else { return false }
        errorMessage = nil

        guard !oldPassword.isEmpty, !newPassword.isEmpty, !confirmPassword.isEmpty else {
            errorMessage = "Please fill all fields"
            return false
        }
        guard newPassword == confirmPassword else {
            errorMessage = "Passwords do not match"
            return false
        }

        isSaving = true
        defer { isSaving = false }

        do {
            let response = try await api.changePassword(
                ChangePasswordRequest(
                    oldPassword: oldPassword,
                    newPassword: newPassword,
                    oneTimePassword: ""
                )
            )
            ToastManager.shared.show(type: .success, message: response.data.message)
            return true
        } catch {
            // Show backend validation message when possible.
            if let apiError = error as? APIError {
                errorMessage = apiError.errorMessage
                ToastManager.shared.show(type: .error, message: apiError.errorMessage)
            } else {
                errorMessage = error.localizedDescription
                ToastManager.shared.show(type: .error, message: error.localizedDescription)
            }
            return false
        }
    }
}

