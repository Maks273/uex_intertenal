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
    @Published var codes: [String]
    @Published var isFirstResponders: [Bool]
    @Published var rememberDevice: Bool
    @Published var isSaving: Bool
    @Published var errorMessage: String?

    init(
        api: APIManagerProtocol = APIManager(),
        accountViewModel: AccountFlowViewModel,
        purpose: Purpose,
        codeLength: Int = 6
    ) {
        self.api = api
        self.accountViewModel = accountViewModel
        self.purpose = purpose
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

    func changeFirstResponder(_ index: Int) {
        guard index >= 0 && index < isFirstResponders.count else { return }
        isFirstResponders = isFirstResponders.indices.map { $0 == index }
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
                let token = KeychainManager.shared.getAccessToken() ?? ""
                let request = TwoFactorVerifyRequest(token: token, oneTimePassword: code)
                let response = try await api.enableTwoFactor(request)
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

@MainActor
final class TwoFactorSetupViewModel: ObservableObject {
    private let api: APIManagerProtocol
    let accountViewModel: AccountFlowViewModel

    @Published private(set) var secret: String?
    @Published private(set) var qrText: String?
    @Published private(set) var isLoading: Bool = false
    @Published var errorMessage: String?

    init(api: APIManagerProtocol = APIManager(), accountViewModel: AccountFlowViewModel) {
        self.api = api
        self.accountViewModel = accountViewModel
    }

    func loadSecret() async {
        guard !isLoading else { return }
        isLoading = true
        defer { isLoading = false }

        do {
            let response = try await api.generateTwoFactorSecret()
            secret = response.data.secret
            qrText = response.data.otpauthUrl ?? response.data.qrCode ?? response.data.secret
        } catch {
            let msg = (error as? APIError)?.errorMessage ?? error.localizedDescription
            errorMessage = msg
            ToastManager.shared.show(type: .error, message: msg)
        }
    }
}
