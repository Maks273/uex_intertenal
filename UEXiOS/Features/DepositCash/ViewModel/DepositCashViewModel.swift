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
    private var needsPaymentMethodsRefreshOnAppear: Bool = false
    private var cancellables = Set<AnyCancellable>()
    /// Full list of fiat currencies from deposit/init (before filtering by payment method).
    private var allFiatCurrencies: [CurrencyOption] = []
    /// Currency IDs that support each payment method type (built from getDepositPaymentMethods per currency).
    private var currencyIdsByPaymentMethodType: [CashPaymentMethodType: Set<Int>] = [:]
    /// Deposit API payment methods per currency (id + alias). Used to send deposit type id in fees-limit, not withdrawal setting's paymentMethodId.
    private var depositPaymentMethodsByCurrency: [Int: [DepositPaymentMethodItem]] = [:]

    init(api: APIManagerProtocol, preselectedCurrencyCode: String? = nil) {
        self.api = api
        self.preselectedCurrencyCode = preselectedCurrencyCode
        if let code = preselectedCurrencyCode?.uppercased(),
           let match = availableCurrencies.first(where: { $0.code.uppercased() == code }) {
            selectedCurrency = match
        }
        setupBindings()
    }

    /// Loads allowed fiat currencies from GET /api/v3/deposit/init (only type == "fiat"), withdrawal settings, and deposit payment methods per currency to filter currencies by payment method (same as Withdraw).
    func loadCurrencies() async {
        do {
            let response = try await api.getDepositInit()
            guard let list = response.data?.activeCurrencyList, !list.isEmpty else { return }
            let previousCurrencyId = selectedCurrency?.currencyId
            let previousCurrencyCode = selectedCurrency?.code.uppercased()
            let fiatOnly = list.filter { ($0.type ?? "").lowercased() == "fiat" }
            let source = fiatOnly.isEmpty ? list : fiatOnly
            let currencies = source.map { item in
                CurrencyOption(id: UUID(), code: item.code, name: item.code, currencyId: item.id)
            }
            allFiatCurrencies = currencies
            availableCurrencies = currencies

            // Load withdrawal settings so payment method dropdown is populated (like Withdraw).
            let settingsResponse = try? await api.getWithdrawalSettings()
            if let allSettings = settingsResponse?.data, !allSettings.isEmpty {
                let list = allSettings.map { mapSetting($0) }
                availablePaymentMethods = list.sorted(by: { $0.label.localizedCaseInsensitiveCompare($1.label) == .orderedAscending })
            }

            // Build currencyIdsByPaymentMethodType so we can filter currencies by selected payment method.
            await buildCurrencyIdsByPaymentMethodType(currencies: currencies)

            // Apply payment-method filter and restore selection.
            applyCurrencyFilter(for: selectedPaymentMethod)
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

    /// Loads getDepositPaymentMethods for each currency and builds currencyIdsByPaymentMethodType (and depositPaymentMethodsByCurrency).
    private func buildCurrencyIdsByPaymentMethodType(currencies: [CurrencyOption]) async {
        var map: [CashPaymentMethodType: Set<Int>] = [:]
        for type in CashPaymentMethodType.allCases {
            map[type] = []
        }
        await withTaskGroup(of: (Int, [DepositPaymentMethodItem]).self) { group in
            for currency in currencies {
                guard let currencyId = currency.currencyId else { continue }
                group.addTask {
                    let dict = (try? await self.api.getDepositPaymentMethods(currencyId: currencyId))?.data?.paymentMethods
                    let methodList = dict.map { Array($0.values) } ?? []
                    return (currencyId, methodList)
                }
            }
            for await (currencyId, items) in group {
                depositPaymentMethodsByCurrency[currencyId] = items
                for item in items {
                    if let type = paymentMethodType(for: item) {
                        map[type, default: []].insert(currencyId)
                    }
                }
            }
        }
        currencyIdsByPaymentMethodType = map
    }

    /// Maps a deposit API payment method item to app CashPaymentMethodType (by alias/name).
    private func paymentMethodType(for item: DepositPaymentMethodItem) -> CashPaymentMethodType? {
        let a = (item.alias ?? item.name).lowercased()
        for type in CashPaymentMethodType.allCases {
            let aliases = depositAliasForPaymentMethodType(type)
            if aliases.contains(where: { a.contains($0) || $0.contains(a) }) {
                return type
            }
        }
        return nil
    }

    /// Filters availableCurrencies by selected payment method (same as Withdraw). When method is nil, shows all fiat currencies.
    private func applyCurrencyFilter(for method: WithdrawalSettingItem?) {
        guard !allFiatCurrencies.isEmpty else { return }
        if let method = method, let allowedIds = currencyIdsByPaymentMethodType[method.type], !allowedIds.isEmpty {
            availableCurrencies = allFiatCurrencies.filter { cur in
                guard let id = cur.currencyId else { return false }
                return allowedIds.contains(id)
            }
        } else {
            availableCurrencies = allFiatCurrencies
        }
        if let selected = selectedCurrency,
           !availableCurrencies.contains(where: { $0.currencyId == selected.currencyId }) {
            selectedCurrency = availableCurrencies.first
            amountText = ""
        }
        feesLimitData = nil
    }

    private func setupBindings() {
        $selectedPaymentMethod
            .removeDuplicates(by: { $0?.id == $1?.id })
            .sink { [weak self] method in
                guard let self else { return }
                self.applyCurrencyFilter(for: method)
                if method != nil {
                    self.amountText = ""
                }
            }
            .store(in: &cancellables)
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

    /// Platform email where user sends Zelle funds (for confirm screen). Can be overridden by API later.
    var zelleDepositEmail: String {
        "zellepay@uexapp.com"
    }

    /// Selected Zelle method's identifier (zelleId or email) for display on confirm screen.
    var zelleSelectedMethodDisplay: String? {
        guard let method = selectedPaymentMethod, method.type == .zelle else { return nil }
        let value = (method.zelleId ?? method.email)?.trimmingCharacters(in: .whitespacesAndNewlines)
        return value?.isEmpty == false ? value : nil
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

    /// Loads payment methods for deposit: user's saved withdrawal settings filtered by deposit-allowed types for the selected currency (same pattern as Withdraw — shows email, card, etc.).
    /// - Parameter setPreference: when true (e.g. from main Deposit screen), sets selectedPaymentMethod to API preference or first; when false (from selection screen), leaves selection unchanged.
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
            // 1) User's saved payment methods (withdrawal settings) — same list as in Withdraw Cash, no filter by deposit API type ids (IDs may differ between APIs).
            let settingsResponse = try await api.getWithdrawalSettings()
            let allSettings = settingsResponse.data ?? []
            let list = allSettings.map { mapSetting($0) }
            availablePaymentMethods = list.sorted(by: { $0.label.localizedCaseInsensitiveCompare($1.label) == .orderedAscending })

            // 2) Load deposit payment methods for this currency (for preference and for fees-limit type id mapping).
            let depositResponse = try? await api.getDepositPaymentMethods(currencyId: currencyId)
            if let methods = depositResponse?.data?.paymentMethods {
                depositPaymentMethodsByCurrency[currencyId] = Array(methods.values)
            }
            // Filter to only payment methods supported for this currency (same as Withdraw: currency filters methods).
            availablePaymentMethods = availablePaymentMethods.filter { method in
                depositPaymentMethodTypeId(for: method, currencyId: currencyId) != nil
            }
            if setPreference {
                let stillInList = previousSelection.flatMap { cur in availablePaymentMethods.first(where: { $0.id == cur.id }) }
                if let keep = stillInList {
                    selectedPaymentMethod = keep
                } else if let pref = depositResponse?.data?.preference, let prefId = Int(pref) {
                    let preferred = availablePaymentMethods.first(where: { $0.id == prefId })
                        ?? availablePaymentMethods.first(where: { $0.paymentMethodId == prefId })
                    if let preferred { selectedPaymentMethod = preferred }
                }
                if selectedPaymentMethod == nil, let first = availablePaymentMethods.first {
                    selectedPaymentMethod = first
                }
                if selectedPaymentMethod?.type == .wire {
                    await loadWireTransferTypes()
                }
            } else {
                if let cur = selectedPaymentMethod, !availablePaymentMethods.contains(where: { $0.id == cur.id }) {
                    selectedPaymentMethod = nil
                    wireTransferTypes = []
                    selectedWireTransferType = nil
                } else if selectedPaymentMethod?.type == .wire {
                    await loadWireTransferTypes()
                }
            }

            // 3) Load countries for bank/wire detail display.
            let countriesResponse = try? await api.getCountries()
            availableCountries = countriesResponse?.data ?? []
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

    /// Resolves deposit API payment method type id for the selected withdrawal setting. Fees-limit API expects this id, not the withdrawal setting's paymentMethodId.
    private func depositPaymentMethodTypeId(for method: WithdrawalSettingItem, currencyId: Int) -> Int? {
        let list = depositPaymentMethodsByCurrency[currencyId] ?? []
        let aliasToMatch = depositAliasForPaymentMethodType(method.type)
        return list.first { item in
            let a = (item.alias ?? item.name).lowercased()
            return aliasToMatch.contains { a.contains($0) || $0.contains(a) }
        }?.id
    }

    /// Possible deposit API aliases for each app payment method type (backend may use different id spaces).
    private func depositAliasForPaymentMethodType(_ type: CashPaymentMethodType) -> [String] {
        switch type {
        case .paypal: return ["paypal"]
        case .zelle: return ["zelle"]
        case .wise: return ["wise"]
        case .wire, .bank: return ["wiretransfer", "wire", "bank"]
        case .card: return ["visa", "mastercard", "card", "applepay", "googlepay"]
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
        if depositPaymentMethodsByCurrency[currencyId] == nil {
            if let depositResponse = try? await api.getDepositPaymentMethods(currencyId: currencyId),
               let methods = depositResponse.data?.paymentMethods {
                depositPaymentMethodsByCurrency[currencyId] = Array(methods.values)
            }
        }
        guard let depositTypeId = depositPaymentMethodTypeId(for: method, currencyId: currencyId) else {
            feesLimitData = nil
            return
        }

        isFeesLoading = true
        defer { isFeesLoading = false }
        do {
            let request = DepositFeesLimitRequest(currencyId: currencyId, paymentMethodId: depositTypeId, amount: amount)
            let response = try await api.getDepositFeesLimit(request: request)
            feesLimitData = response.data
        } catch {
            feesLimitData = nil
            let message = APIError.userFacingMessage(from: error)
            ToastManager.shared.show(type: .error, message: message)
        }
    }

    /// Requests confirm URL and returns it for opening in WebView. Sends Bearer token via API.
    /// API expects currency_id, payment_method (deposit type id, e.g. 19 for Wire Transfer), amount, and wire_transfer_type only for Wire Transfer.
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
        if depositPaymentMethodsByCurrency[currencyId] == nil {
            if let depositResponse = try? await api.getDepositPaymentMethods(currencyId: currencyId),
               let methods = depositResponse.data?.paymentMethods {
                depositPaymentMethodsByCurrency[currencyId] = Array(methods.values)
            }
        }
        guard let depositTypeId = depositPaymentMethodTypeId(for: method, currencyId: currencyId) else {
            ToastManager.shared.show(type: .error, message: "This payment method is not available for the selected currency.")
            return nil
        }

        isConfirmUrlLoading = true
        defer { isConfirmUrlLoading = false }
        var request = DepositConfirmUrlRequest(currencyId: currencyId, paymentMethod: depositTypeId, amount: amount, wireTransferType: nil)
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

    func filteredPaymentMethods(searchText: String) -> [WithdrawalSettingItem] {
        guard !searchText.isEmpty else { return availablePaymentMethods }
        return availablePaymentMethods.filter { method in
            let matchesLabel = method.label.localizedCaseInsensitiveContains(searchText)
            let matchesEmail = method.email?.localizedCaseInsensitiveContains(searchText) ?? false
            let matchesPhone = method.phone?.localizedCaseInsensitiveContains(searchText) ?? false
            let matchesZelle = method.zelleId?.localizedCaseInsensitiveContains(searchText) ?? false
            let matchesWise = method.wiseTag?.localizedCaseInsensitiveContains(searchText) ?? false
            let matchesAccount = method.accountName?.localizedCaseInsensitiveContains(searchText) ?? false
            let matchesBank = method.bankName?.localizedCaseInsensitiveContains(searchText) ?? false
            return matchesLabel || matchesEmail || matchesPhone || matchesZelle || matchesWise || matchesAccount || matchesBank
        }
    }

    var paymentMethodsEmptyTitleText: String {
        isPaymentMethodsLoading ? "Loading..." : "No payment methods available"
    }

    var paymentMethodsEmptySubTitleText: String {
        isPaymentMethodsLoading
            ? "Please wait while we load your payment methods."
            : "Add a payment method to continue with your transaction."
    }

    /// Call before pushing to Withdrawal Settings so that when user returns, payment methods are refreshed.
    func markPaymentMethodsNeedsRefreshOnAppear() {
        needsPaymentMethodsRefreshOnAppear = true
    }

    /// Call from selection screen onAppear; refreshes payment methods if user just returned from adding/editing in Withdrawal Settings.
    func refreshPaymentMethodsIfNeededOnAppear() async {
        guard needsPaymentMethodsRefreshOnAppear else { return }
        needsPaymentMethodsRefreshOnAppear = false
        await loadPaymentMethods(force: true, setPreference: false)
    }

    /// Ensures payment methods are loaded when opening the selection screen (same pattern as Withdraw).
    func ensurePaymentMethodsLoaded() async {
        guard selectedCurrency != nil else { return }
        guard availablePaymentMethods.isEmpty else { return }
        await loadPaymentMethods(force: false, setPreference: false)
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

