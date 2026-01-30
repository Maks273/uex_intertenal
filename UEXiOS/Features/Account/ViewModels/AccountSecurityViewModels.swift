//
//  AccountSecurityViewModels.swift
//  UEXiOS
//
//  Created by Maks Paidych on 2026-01-30.
//

import Combine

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
    @Published var selectedMethod: TwoFactorMethod
    @Published var requireTransactions: Bool
    @Published var isMethodSheetPresented: Bool

    init(
        selectedMethod: TwoFactorMethod = .disabled,
        requireTransactions: Bool = false,
        isMethodSheetPresented: Bool = false
    ) {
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
    @Published var oldPassword: String
    @Published var newPassword: String
    @Published var confirmPassword: String

    init(oldPassword: String = "", newPassword: String = "", confirmPassword: String = "") {
        self.oldPassword = oldPassword
        self.newPassword = newPassword
        self.confirmPassword = confirmPassword
    }
}

@MainActor
final class TwoFactorVerificationViewModel: ObservableObject {
    @Published var codes: [String]
    @Published var isFirstResponders: [Bool]
    @Published var rememberDevice: Bool

    init(codeLength: Int = 6) {
        self.codes = Array(repeating: "", count: codeLength)
        self.isFirstResponders = Array(repeating: false, count: codeLength)
        self.rememberDevice = false
        if !isFirstResponders.isEmpty {
            isFirstResponders[0] = true
        }
    }

    var code: String {
        codes.joined()
    }

    func changeFirstResponder(_ index: Int) {
        guard index >= 0 && index < isFirstResponders.count else { return }
        isFirstResponders = isFirstResponders.indices.map { $0 == index }
    }
}
