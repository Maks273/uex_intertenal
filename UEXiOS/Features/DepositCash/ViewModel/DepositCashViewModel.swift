//
//  DepositCashViewModel.swift
//  UEXiOS
//
//  Created by Maks Paidych on 23.01.2026.
//

import Foundation
import Combine

@MainActor class DepositCashViewModel: ObservableObject {
    @Published var selectedPaymentMethod: WithdrawalSettingItem?
    @Published var selectedCurrency: CurrencyOption?
    @Published var amountText: String = ""
    @Published var selectedFeePayment: FeePaymentOption = .usd
    @Published var paymentMethodSearchText: String = ""
    @Published var errorMessage: String?
    @Published private(set) var isPaymentMethodsLoading: Bool = false
    
    @Published var availableCurrencies: [CurrencyOption] = [
        CurrencyOption(code: "USD", name: "US Dollar"),
        CurrencyOption(code: "EUR", name: "Euro"),
        CurrencyOption(code: "GBP", name: "British Pound"),
        CurrencyOption(code: "CAD", name: "Canadian Dollar"),
        CurrencyOption(code: "AUD", name: "Australian Dollar")
    ]
    
    @Published private(set) var availablePaymentMethods: [WithdrawalSettingItem] = []
    @Published private(set) var availableCountries: [CountryResponse] = []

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

    /// Loads currencies from API (fiat + crypto), excluding metals/commodities. Keeps default list on failure.
    func loadCurrencies() async {
        do {
            let response = try await api.getCurrencies()
            let filtered = response.data.filter { !isMetal($0) }
            availableCurrencies = filtered.map { CurrencyOption(id: UUID(), code: $0.code, name: $0.name) }
            if let code = preselectedCurrencyCode?.uppercased(),
               let match = availableCurrencies.first(where: { $0.code.uppercased() == code }) {
                selectedCurrency = match
            }
        } catch {
            // Keep default fiat list on failure
        }
    }

    private func isMetal(_ currency: CurrencyDetail) -> Bool {
        let type = currency.type?.lowercased() ?? ""
        if type == "metal" || type == "commodities" { return true }
        if currency.chain?.shortName.uppercased() == "METAL" { return true }
        return false
    }

    var selectedCurrencyCode: String {
        selectedCurrency?.code ?? "USD"
    }

    var selectedPaymentMethodTitle: String {
        selectedPaymentMethod?.label ?? ""
    }
    
    var availableBalanceText: String {
        let code = selectedCurrency?.code ?? "USD"
        return "500 \(code)"
    }
    
    var feeText: String {
        let code = selectedCurrency?.code ?? "USD"
        return "\(code) 0.05"
    }
    
    var totalText: String {
        let code = selectedCurrency?.code ?? "USD"
        let amount = amountText.isEmpty ? "1" : amountText
        return "\(code) \(amount)"
    }

    func setMaxAmount() {
        amountText = "500"
    }

    func loadPaymentMethods(force: Bool = false) async {
        guard !isPaymentMethodsLoading else { return }
        guard force || availablePaymentMethods.isEmpty else { return }

        isPaymentMethodsLoading = true
        defer { isPaymentMethodsLoading = false }

        do {
            async let settingsTask = api.getWithdrawalSettings()
            async let countriesTask = api.getCountries()

            let settingsResponse = try await settingsTask
            let countriesResponse = try await countriesTask

            availablePaymentMethods = settingsResponse.data.map { mapSetting($0) }
            availableCountries = countriesResponse.data

            if let selected = selectedPaymentMethod,
               let updated = availablePaymentMethods.first(where: { $0.id == selected.id }) {
                selectedPaymentMethod = updated
            }
        } catch {
            errorMessage = "Failed to load payment methods."
        }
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

