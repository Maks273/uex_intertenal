//
//  TwoFactorVerificationViewModel.swift
//  UEXiOS
//
//  Created by Maks Paidych on 04.02.2026.
//

import Combine
import Foundation


@MainActor
final class TwoFactorVerificationViewModel: ObservableObject {
    enum Purpose {
        case enable
        case disable
    }

    private let api: APIManagerProtocol
    private let accountViewModel: AccountFlowViewModel
    private let purpose: Purpose
    let canDismiss: Bool
    @Published var codes: [String]
    @Published var isFirstResponders: [Bool]
    @Published var rememberDevice: Bool
    @Published var isSaving: Bool
    @Published var errorMessage: String?

    init(
        api: APIManagerProtocol = APIManager(),
        accountViewModel: AccountFlowViewModel,
        purpose: Purpose,
        canDismiss: Bool = true,
        codeLength: Int = 6
    ) {
        self.api = api
        self.accountViewModel = accountViewModel
        self.purpose = purpose
        self.canDismiss = canDismiss
        self.codes = Array(repeating: "", count: codeLength)
        self.isFirstResponders = Array(repeating: false, count: codeLength)
        self.rememberDevice = false
        self.isSaving = false
        if !isFirstResponders.isEmpty {
            isFirstResponders[0] = true
        }
    }

    var code: String {
        codes.joined()
    }
    
    var popCountOnSuccess: Int {
        purpose == .enable ? 3 : 1
    }

    func changeFirstResponder(_ index: Int) {
        guard index >= 0 && index < isFirstResponders.count else { return }
        isFirstResponders = isFirstResponders.indices.map { $0 == index }
    }

    func setCode(at index: Int, value: String) {
        guard index >= 0 && index < codes.count else { return }
        var newCodes = codes
        newCodes[index] = value
        codes = newCodes
    }

    func setCodes(_ newCodes: [String]) {
        var c = codes
        let prefix = Array(newCodes.prefix(codes.count))
        for (i, value) in prefix.enumerated() {
            c[i] = value
        }
        for i in prefix.count..<c.count {
            c[i] = ""
        }
        codes = c
    }

    func hideKeyboard() {
        isFirstResponders = Array(repeating: false, count: isFirstResponders.count)
    }

    func submit() async -> Bool {
        guard !isSaving else { return false }
        errorMessage = nil
        guard code.count == codes.count else { return false }

        isSaving = true
        defer { isSaving = false }

        do {
            switch purpose {
            case .enable:
                // Backend may require verifying the code first.
                _ = try await api.verifyTwoFactorCode(TwoFactorVerifyRequest(token: "", oneTimePassword: code))
                let response = try await api.enableTwoFactor(TwoFactorCodeRequest(code: code))
                ToastManager.shared.show(type: .success, message: response.data.message)
            case .disable:
                let response = try await api.disableTwoFactor(TwoFactorCodeRequest(code: code))
                ToastManager.shared.show(type: .success, message: response.data.message)
            }

            // Refresh user so Account toggle reflects backend state.
            let refreshed = try await api.getUser()
            accountViewModel.user = refreshed.data
            return true
        } catch {
            if let apiError = error as? APIError {
                errorMessage = apiError.errorMessage
            } else {
                errorMessage = error.localizedDescription
            }
            ToastManager.shared.show(type: .error, message: errorMessage ?? "Something went wrong")
            return false
        }
    }
}


