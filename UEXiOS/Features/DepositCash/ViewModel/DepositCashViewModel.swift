//
//  DepositCashViewModel.swift
//  UEXiOS
//
//  Created by Maks Paidych on 23.01.2026.
//

import Foundation
import Combine
import UIKit

@MainActor class DepositCashViewModel: ObservableObject {
    @Published var selectedPaymentMethod: WithdrawalSettingItem?
    @Published var selectedCurrency: CurrencyOption?
    @Published var amountText: String = ""
    @Published var selectedFeePayment: FeePaymentOption = .usd
    @Published var paymentMethodSearchText: String = ""
    @Published var errorMessage: String?
    @Published private(set) var isPaymentMethodsLoading: Bool = false
    @Published private(set) var isFeesLoading: Bool = false
    @Published private(set) var isConfirmUrlLoading: Bool = false

    @Published var availableCurrencies: [CurrencyOption] = [
        CurrencyOption(code: "USD", name: "US Dollar"),
        CurrencyOption(code: "EUR", name: "Euro"),
        CurrencyOption(code: "GBP", name: "British Pound"),
        CurrencyOption(code: "CAD", name: "Canadian Dollar"),
        CurrencyOption(code: "AUD", name: "Australian Dollar")
    ]

    @Published private(set) var availablePaymentMethods: [WithdrawalSettingItem] = []
    @Published private(set) var availableCountries: [CountryResponse] = []
    @Published var wireTransferTypes: [String] = []
    @Published var selectedWireTransferType: String?
    @Published private(set) var feesLimitData: DepositFeesLimitData?
    /// Balance per currencyId from GET /api/balances (for available balance display).
    @Published private(set) var balanceByCurrencyId: [Int: String] = [:]
    /// Set to true after user completes confirmation in WebView.
    @Published var depositCompleted: Bool = false
    /// When set, the confirm WebView should be presented with this URL.
    @Published var confirmWebViewURL: URL?

    let api: APIManagerProtocol
    private let preselectedCurrencyCode: String?

    init(api: APIManagerProtocol, preselectedCurrencyCode: String? = nil) {
        self.api = api
        self.preselectedCurrencyCode = preselectedCurrencyCode
        if let code = preselectedCurrencyCode?.uppercased(),
           let match = availableCurrencies.first(where: { $0.code.uppercased() == code }) {
            selectedCurrency = match
        }
    }

    /// Loads allowed fiat currencies from GET /api/v3/deposit/init (only type == "fiat").
    func loadCurrencies() async {
        do {
            let response = try await api.getDepositInit()
            guard let list = response.data?.activeCurrencyList, !list.isEmpty else { return }
            let previousCurrencyId = selectedCurrency?.currencyId
            let previousCurrencyCode = selectedCurrency?.code.uppercased()
            let fiatOnly = list.filter { ($0.type ?? "").lowercased() == "fiat" }
            let source = fiatOnly.isEmpty ? list : fiatOnly
            availableCurrencies = source.map { item in
                CurrencyOption(id: UUID(), code: item.code, name: item.code, currencyId: item.id)
            }
            if let prevId = previousCurrencyId,
               let kept = availableCurrencies.first(where: { $0.currencyId == prevId }) {
                selectedCurrency = kept
            } else if let code = previousCurrencyCode,
                      let kept = availableCurrencies.first(where: { $0.code.uppercased() == code }) {
                selectedCurrency = kept
            } else {
                let defaultId = response.data?.defaultWallet
                if let id = defaultId, let match = availableCurrencies.first(where: { $0.currencyId == id }) {
                    selectedCurrency = match
                } else if let first = availableCurrencies.first {
                    selectedCurrency = first
                }
            }
            if let code = preselectedCurrencyCode?.uppercased(),
               let match = availableCurrencies.first(where: { $0.code.uppercased() == code }) {
                selectedCurrency = match
            }
        } catch {
            // Keep default list on failure
        }
        await loadBalances()
    }

    /// Loads balances from GET /api/balances for available balance display.
    func loadBalances() async {
        do {
            let response = try await api.getBalances()
            let list = response.data
            balanceByCurrencyId = Dictionary(uniqueKeysWithValues: list.map { ($0.currencyId, $0.balance) })
        } catch {
            balanceByCurrencyId = [:]
        }
    }

    var selectedCurrencyCode: String {
        selectedCurrency?.code ?? "USD"
    }

    /// True when user can proceed to Review order: payment method and currency selected, amount entered and > 0.
    var isReviewOrderEnabled: Bool {
        guard selectedPaymentMethod != nil, selectedCurrency != nil else { return false }
        let amount = amountText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !amount.isEmpty, let value = Double(amount), value > 0 else { return false }
        return true
    }

    var selectedCurrencyId: Int? {
        selectedCurrency?.currencyId
    }

    var selectedPaymentMethodTitle: String {
        selectedPaymentMethod?.label ?? ""
    }

    /// Email address where user sends Zelle funds (for confirm screen). Replace with API value when available.
    var zelleDepositEmail: String {
        "zellepay@uexapp.com"
    }

    func copyZelleDepositEmail() {
        UIPasteboard.general.string = zelleDepositEmail
        ToastManager.shared.show(type: .success, message: "Email copied to clipboard")
    }

    var availableBalanceText: String {
        let code = selectedCurrency?.code ?? "USD"
        guard let currencyId = selectedCurrency?.currencyId,
              let balance = balanceByCurrencyId[currencyId] else {
            return "0 \(code)"
        }
        return "\(balance) \(code)"
    }

    var feeText: String {
        if let data = feesLimitData, let formatted = data.formattedTotalFees, let code = data.currencyCode {
            return "\(code) \(formatted)"
        }
        let code = selectedCurrency?.code ?? "USD"
        return "\(code) 0"
    }

    var totalText: String {
        if let data = feesLimitData, let formatted = data.formattedTotalAmount, let code = data.currencyCode {
            return "\(code) \(formatted)"
        }
        let code = selectedCurrency?.code ?? "USD"
        let amount = amountText.isEmpty ? "0" : amountText
        return "\(code) \(amount)"
    }

    func setMaxAmount() {
        guard let currencyId = selectedCurrency?.currencyId else {
            amountText = "0"
            return
        }
        amountText = balanceByCurrencyId[currencyId] ?? "0"
    }

    /// Loads payment methods for selected currency from POST /api/v3/deposit/payment-methods.
    /// - Parameter setPreference: when true (e.g. from main Deposit screen), sets selectedPaymentMethod to API preference or first; when false (from selection screen), leaves selection unchanged so opening the picker doesn't trigger an immediate pop.
    func loadPaymentMethods(force: Bool = false, setPreference: Bool = true) async {
        guard let currencyId = selectedCurrency?.currencyId else { return }
        guard !isPaymentMethodsLoading else { return }
        guard force || availablePaymentMethods.isEmpty else { return }

        isPaymentMethodsLoading = true
        defer { isPaymentMethodsLoading = false }
        let previousSelection = selectedPaymentMethod
        availablePaymentMethods = []
        if setPreference {
            selectedPaymentMethod = nil
            wireTransferTypes = []
            selectedWireTransferType = nil
        }

        do {
            let response = try await api.getDepositPaymentMethods(currencyId: currencyId)
            guard let methods = response.data?.paymentMethods else { return }
            let list = methods.values.map { mapDepositPaymentMethod($0) }
            availablePaymentMethods = list.sorted(by: { $0.label < $1.label })
            if setPreference {
                let stillInList = previousSelection.flatMap { cur in availablePaymentMethods.first(where: { $0.id == cur.id }) }
                if let keep = stillInList {
                    selectedPaymentMethod = keep
                } else if let pref = response.data?.preference, let id = Int(pref),
                          let preferred = availablePaymentMethods.first(where: { $0.id == id }) {
                    selectedPaymentMethod = preferred
                } else if let first = availablePaymentMethods.first {
                    selectedPaymentMethod = first
                }
                if selectedPaymentMethod?.type == .wire {
                    await loadWireTransferTypes()
                }
            } else {
                // No default selection: clear if current selection is not in the new list (e.g. after currency change).
                if let cur = selectedPaymentMethod, !availablePaymentMethods.contains(where: { $0.id == cur.id }) {
                    selectedPaymentMethod = nil
                    wireTransferTypes = []
                    selectedWireTransferType = nil
                } else if selectedPaymentMethod?.type == .wire {
                    await loadWireTransferTypes()
                }
            }
        } catch {
            let message = APIError.userFacingMessage(from: error)
            errorMessage = message
            ToastManager.shared.show(type: .error, message: message)
        }
    }

    /// GET /api/v3/deposit/wire-transfer-types (for Wire Transfer method).
    func loadWireTransferTypes() async {
        do {
            let response = try await api.getDepositWireTransferTypes()
            wireTransferTypes = response.data?.wireTransferTypes ?? []
            if selectedWireTransferType == nil, let first = wireTransferTypes.first {
                selectedWireTransferType = first
            }
        } catch {
            wireTransferTypes = []
        }
    }

    /// Loads fees for current currency, payment method, amount. Call when params change.
    func loadFeesLimit() async {
        guard let currencyId = selectedCurrency?.currencyId,
              let method = selectedPaymentMethod else {
            feesLimitData = nil
            return
        }
        let amount = amountText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !amount.isEmpty, Double(amount) != nil else {
            feesLimitData = nil
            return
        }

        isFeesLoading = true
        defer { isFeesLoading = false }
        do {
            let request = DepositFeesLimitRequest(currencyId: currencyId, paymentMethodId: method.id, amount: amount)
            let response = try await api.getDepositFeesLimit(request: request)
            feesLimitData = response.data
        } catch {
            feesLimitData = nil
            let message = APIError.userFacingMessage(from: error)
            ToastManager.shared.show(type: .error, message: message)
        }
    }

    /// Requests confirm URL and returns it for opening in WebView. Sends Bearer token via API.
    func requestConfirmUrl() async -> URL? {
        print("[DepositCash] requestConfirmUrl() called")
        guard let currencyId = selectedCurrency?.currencyId,
              let method = selectedPaymentMethod else {
            print("[DepositCash] requestConfirmUrl guard failed: currencyId=\(selectedCurrency?.currencyId ?? -1), method=\(selectedPaymentMethod != nil)")
            return nil
        }
        let amount = amountText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !amount.isEmpty else {
            print("[DepositCash] requestConfirmUrl guard failed: amount empty")
            return nil
        }

        isConfirmUrlLoading = true
        defer { isConfirmUrlLoading = false }
        var request = DepositConfirmUrlRequest(currencyId: currencyId, paymentMethod: method.id, amount: amount, wireTransferType: nil)
        if method.type == .wire, let wireType = selectedWireTransferType {
            request.wireTransferType = wireType
        }
        do {
            print("[DepositCash] requestConfirmUrl calling API...")
            let response = try await api.getDepositConfirmUrl(request: request)
            let urlString = response.data?.confirmUrl?.trimmingCharacters(in: .whitespacesAndNewlines)
            print("[DepositCash] requestConfirmUrl API success, confirmUrl raw: \(urlString ?? "nil")")
            guard let urlString = urlString, !urlString.isEmpty else {
                print("[DepositCash] requestConfirmUrl no confirmUrl in response")
                return nil
            }
            let cleaned = urlString.replacingOccurrences(of: "\\/", with: "/")
            let url = URL(string: cleaned) ?? URL(string: urlString)
            if let url {
                print("[DepositCash] requestConfirmUrl setting confirmWebViewURL = \(url.absoluteString)")
                confirmWebViewURL = url
                print("[DepositCash] requestConfirmUrl confirmWebViewURL set, now = \(confirmWebViewURL?.absoluteString ?? "nil")")
                return url
            }
            print("[DepositCash] requestConfirmUrl URL(string:) failed for: \(cleaned)")
            return nil
        } catch {
            print("[DepositCash] requestConfirmUrl error: \(error)")
            let message = APIError.userFacingMessage(from: error)
            errorMessage = message
            ToastManager.shared.show(type: .error, message: message)
            return nil
        }
    }

    private func mapDepositPaymentMethod(_ item: DepositPaymentMethodItem) -> WithdrawalSettingItem {
        WithdrawalSettingItem(
            id: item.id,
            paymentMethodId: item.id,
            label: item.name,
            img: "",
            email: nil,
            phone: nil,
            zelleId: nil,
            wiseTag: nil,
            accountName: nil,
            accountNumber: nil,
            bankName: nil,
            branchName: nil,
            branchCity: nil,
            billingAddress: nil,
            swiftCode: nil,
            country: nil
        )
    }

    var filteredPaymentMethods: [WithdrawalSettingItem] {
        guard !paymentMethodSearchText.isEmpty else { return availablePaymentMethods }
        return availablePaymentMethods.filter { method in
            let matchesLabel = method.label.localizedCaseInsensitiveContains(paymentMethodSearchText)
            let matchesEmail = method.email?.localizedCaseInsensitiveContains(paymentMethodSearchText) ?? false
            let matchesPhone = method.phone?.localizedCaseInsensitiveContains(paymentMethodSearchText) ?? false
            let matchesZelle = method.zelleId?.localizedCaseInsensitiveContains(paymentMethodSearchText) ?? false
            let matchesWise = method.wiseTag?.localizedCaseInsensitiveContains(paymentMethodSearchText) ?? false
            let matchesAccount = method.accountName?.localizedCaseInsensitiveContains(paymentMethodSearchText) ?? false
            let matchesBank = method.bankName?.localizedCaseInsensitiveContains(paymentMethodSearchText) ?? false
            return matchesLabel || matchesEmail || matchesPhone || matchesZelle || matchesWise || matchesAccount || matchesBank
        }
    }

    func paymentMethodTitle(for method: WithdrawalSettingItem) -> String {
        let detail = paymentMethodDetail(for: method)
        return detail == nil ? method.label : "\(method.label):"
    }

    func paymentMethodDetail(for method: WithdrawalSettingItem) -> String? {
        switch method.type {
        case .paypal:
            return nonEmptyValue(method.email)
        case .zelle:
            return nonEmptyValue(method.zelleId) ?? nonEmptyValue(method.email) ?? nonEmptyValue(method.phone)
        case .wise:
            return nonEmptyValue(method.wiseTag)
        case .bank, .wire:
            let bankName = nonEmptyValue(method.bankName) ?? nonEmptyValue(method.accountName)
            let countryName = countryDisplayName(for: method.country)
            return [bankName, countryName].compactMap { $0 }.joined(separator: ", ")
        default:
            return nonEmptyValue(method.email) ?? nonEmptyValue(method.phone)
        }
    }

    private func countryDisplayName(for countryId: Int?) -> String? {
        guard let countryId,
              let country = availableCountries.first(where: { $0.id == countryId }) else {
            return nil
        }
        let name = country.name ?? country.shortName
        let code = country.shortName
        switch (name, code) {
        case let (name?, code?) where !name.isEmpty && !code.isEmpty:
            return "\(name) (\(code))"
        case let (name?, _) where !name.isEmpty:
            return name
        case let (_, code?) where !code.isEmpty:
            return code
        default:
            return nil
        }
    }

    private func nonEmptyValue(_ value: String?) -> String? {
        guard let value, !value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return nil }
        return value
    }

    private func mapSetting(_ response: WithdrawalSettingResponse) -> WithdrawalSettingItem {
        let data = response.paymentMethodData.data
        return WithdrawalSettingItem(
            id: response.id,
            paymentMethodId: response.paymentMethodData.paymentMethodId,
            label: response.paymentMethodData.label,
            img: response.paymentMethodData.img ?? "",
            email: data?.email,
            phone: data?.phone,
            zelleId: data?.zelleId,
            wiseTag: data?.wiseTag,
            accountName: data?.accountName,
            accountNumber: data?.accountNumber,
            bankName: data?.bankName,
            branchName: data?.bankBranchName,
            branchCity: data?.bankBranchCity,
            billingAddress: data?.bankBranchAddress,
            swiftCode: data?.swiftCode,
            country: data?.countryId
        )
    }
}

