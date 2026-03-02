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
    @Published var selectedDepositPaymentMethod: DepositPaymentMethodItem?
    @Published var selectedCurrency: CurrencyOption?
    @Published var amountText: String = ""
    @Published var selectedFeePayment: FeePaymentOption = .fiat
    @Published var paymentMethodSearchText: String = ""
    @Published var errorMessage: String?
    @Published private(set) var isPaymentMethodsLoading: Bool = false
    @Published private(set) var isFeesLoading: Bool = false
    @Published private(set) var isConfirmUrlLoading: Bool = false
    @Published private(set) var isPerformingInitialLoad: Bool = false

    @Published var availableCurrencies: [CurrencyOption] = [
        CurrencyOption(code: "USD", name: "US Dollar"),
        CurrencyOption(code: "EUR", name: "Euro"),
        CurrencyOption(code: "GBP", name: "British Pound"),
        CurrencyOption(code: "CAD", name: "Canadian Dollar"),
        CurrencyOption(code: "AUD", name: "Australian Dollar")
    ]

    /// Deposit payment methods for selected currency (from POST /api/v3/deposit/payment-methods).
    @Published private(set) var availableDepositPaymentMethods: [DepositPaymentMethodItem] = []
    @Published private(set) var availableCountries: [CountryResponse] = []
    /// From GET /api/v3/deposit/wire-transfer-types when Wire Transfer is selected.
    @Published var wireTransferTypes: [String] = []
    @Published var selectedWireTransferType: String?
    @Published private(set) var feesLimitData: DepositFeesLimitData?
    /// Balance per currencyId from GET /api/balances (for available balance display).
    @Published private(set) var balanceByCurrencyId: [Int: String] = [:]
    /// Set to true after user completes confirmation in WebView.
    @Published var depositCompleted: Bool = false
    /// When set, the confirm WebView should be presented with this URL.
    @Published var confirmWebViewURL: URL?
    /// When set, present ReceiptPDFView (fullScreenCover). Cleared on dismiss.
    @Published var receiptItem: ReceiptPDFItem?

    let api: APIManagerProtocol
    /// User email for Zelle deposit display (send funds to this email).
    private let userEmail: String?
    private let preselectedCurrencyCode: String?
    private var needsPaymentMethodsRefreshOnAppear: Bool = false
    private var cancellables = Set<AnyCancellable>()
    /// Full list of fiat currencies from deposit/init (before filtering by payment method).
    private var allFiatCurrencies: [CurrencyOption] = []
    /// Currency IDs that support each payment method type (built from getDepositPaymentMethods per currency).
    private var currencyIdsByPaymentMethodType: [CashPaymentMethodType: Set<Int>] = [:]
    /// Deposit API payment methods per currency (cached for fees/confirm).
    private var depositPaymentMethodsByCurrency: [Int: [DepositPaymentMethodItem]] = [:]

    private var lastDepositInitTime: Date?
    private var lastLoadPaymentMethodsTime: Date?
    private var lastLoadPaymentMethodsCurrencyId: Int?
    private var lastWireTransferTypesTime: Date?
    private var lastFeesLimitTime: Date?
    private var lastFeesLimitKey: String?
    private static let minIntervalDepositInit: TimeInterval = 2.0
    private static let minIntervalPaymentMethods: TimeInterval = 1.0
    private static let minIntervalWireTransferTypes: TimeInterval = 1.5
    private static let minIntervalFeesLimit: TimeInterval = 0.5
    private var amountDebounceTask: Task<Void, Never>?
    /// When true, initial load has completed at least once; used to avoid duplicate full reload when .task re-fires (e.g. view recreated).
    private var hasCompletedInitialLoad: Bool = false

    init(api: APIManagerProtocol, userEmail: String? = nil, preselectedCurrencyCode: String? = nil) {
        self.api = api
        self.userEmail = userEmail
        self.preselectedCurrencyCode = preselectedCurrencyCode
        if let code = preselectedCurrencyCode?.uppercased(),
           let match = availableCurrencies.first(where: { $0.code.uppercased() == code }) {
            selectedCurrency = match
        }
        setupBindings()
    }

    /// Loads allowed fiat currencies from GET /api/v3/deposit/init (only type == "fiat"), withdrawal settings, and deposit payment methods per currency to filter currencies by payment method (same as Withdraw).
    func loadCurrencies() async {
        let now = Date()
        if let last = lastDepositInitTime, now.timeIntervalSince(last) < Self.minIntervalDepositInit {
            await loadBalances()
            return
        }
        do {
            let response = try await api.getDepositInit()
            lastDepositInitTime = Date()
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

            // Build currencyIdsByPaymentMethodType so we can filter currencies by selected deposit payment method type.
            await buildCurrencyIdsByPaymentMethodType(currencies: currencies)

            // Apply payment-method filter and restore selection.
            applyCurrencyFilter(for: selectedDepositPaymentMethod)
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

    /// Loads getDepositPaymentMethods per currency sequentially with delay to avoid "Too Many Attempts" (422).
    private func buildCurrencyIdsByPaymentMethodType(currencies: [CurrencyOption]) async {
        var map: [CashPaymentMethodType: Set<Int>] = [:]
        for type in CashPaymentMethodType.allCases {
            map[type] = []
        }
        let delayBetweenCalls: UInt64 = 400_000_000 // 0.4s between requests
        for currency in currencies {
            guard let currencyId = currency.currencyId else { continue }
            let dict = (try? await api.getDepositPaymentMethods(currencyId: currencyId))?.data?.paymentMethods
            let methodList = dict.map { Array($0.values) } ?? []
            depositPaymentMethodsByCurrency[currencyId] = methodList
            for item in methodList {
                if let type = paymentMethodType(for: item) {
                    map[type, default: []].insert(currencyId)
                }
            }
            try? await Task.sleep(nanoseconds: delayBetweenCalls)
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

    /// Filters availableCurrencies by selected deposit payment method type. When method is nil, shows all fiat currencies.
    private func applyCurrencyFilter(for method: DepositPaymentMethodItem?) {
        guard !allFiatCurrencies.isEmpty else { return }
        if let method = method, let type = paymentMethodType(for: method), let allowedIds = currencyIdsByPaymentMethodType[type], !allowedIds.isEmpty {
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
        $selectedDepositPaymentMethod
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

    /// Performs initial load: currencies → payment methods → fees. Sets isPerformingInitialLoad so the view can skip duplicate onChange(currency).
    /// Skips the final loadFeesLimit() if we already have fees for the current (currency, method, amount) to avoid duplicate API call when re-opening the screen.
    /// Skips entirely if already loading or if a previous load already completed (avoids duplicate deposit/init, payment-methods, balances when .task runs twice).
    func performInitialLoad() async {
        if isPerformingInitialLoad { return }
        if hasCompletedInitialLoad {
            if let key = currentFeesLimitKey(), lastFeesLimitKey == key, feesLimitData != nil { return }
            await loadFeesLimit()
            return
        }
        isPerformingInitialLoad = true
        defer {
            isPerformingInitialLoad = false
            hasCompletedInitialLoad = true
        }
        await loadCurrencies()
        await loadPaymentMethods(force: true, setPreference: false)
        try? await Task.sleep(nanoseconds: 500_000_000)
        if let key = currentFeesLimitKey(), lastFeesLimitKey == key, feesLimitData != nil {
            return
        }
        await loadFeesLimit()
    }

    /// Current (currencyId, methodId, amount) key if state is valid for a fees request; nil otherwise.
    private func currentFeesLimitKey() -> String? {
        guard let currencyId = selectedCurrency?.currencyId,
              let method = selectedDepositPaymentMethod else { return nil }
        let amount = amountText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !amount.isEmpty, Double(amount) != nil else { return nil }
        return "\(currencyId)-\(method.id)-\(amount)"
    }

    /// Handles currency change (e.g. from picker). No-op if change came from initial load.
    func handleCurrencyChange() async {
        guard !isPerformingInitialLoad else { return }
        await loadPaymentMethods(force: true, setPreference: false)
        try? await Task.sleep(nanoseconds: 500_000_000)
        await loadFeesLimit()
    }

    /// Debounced reaction to amount text change; schedules loadFeesLimit after 0.4s and cancels previous schedule.
    func onAmountTextChanged() {
        amountDebounceTask?.cancel()
        amountDebounceTask = Task {
            do {
                try await Task.sleep(nanoseconds: 400_000_000)
                await loadFeesLimit()
            } catch {}
        }
    }

    /// Handles payment method change: loads wire transfer types if needed, then fees.
    func onPaymentMethodChanged() async {
        if isWireTransferDepositMethod(selectedDepositPaymentMethod) {
            await loadWireTransferTypes()
        }
        await loadFeesLimit()
    }

    /// Handles wire transfer type change; refreshes fees.
    func onWireTransferTypeChanged() async {
        await loadFeesLimit()
    }

    var selectedCurrencyCode: String {
        selectedCurrency?.code ?? "USD"
    }
    
    var feeOptions: [FeeOptionItem] {
        [
            FeeOptionItem(
                id: FeePaymentOption.uexc.id,
                title: FeePaymentOption.uexc.title(),
                isSelected: selectedFeePayment == .uexc,
                onSelect: { self.selectedFeePayment = .uexc }
            ),
            FeeOptionItem(
                id: FeePaymentOption.fiat.id,
                title: FeePaymentOption.fiat.title(fiatCode: selectedCurrencyCode),
                isSelected: selectedFeePayment == .fiat,
                onSelect: { self.selectedFeePayment = .fiat }
            )
        ]
    }

    /// True when user can proceed to Review order: payment method and currency selected, amount entered and > 0.
    var isReviewOrderEnabled: Bool {
        guard selectedDepositPaymentMethod != nil, selectedCurrency != nil else { return false }
        if isWireTransferDepositMethod(selectedDepositPaymentMethod), selectedWireTransferType == nil { return false }
        let amount = amountText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !amount.isEmpty, let value = Double(amount), value > 0 else { return false }
        return true
    }

    var selectedCurrencyId: Int? {
        selectedCurrency?.currencyId
    }

    var selectedPaymentMethodTitle: String {
        selectedDepositPaymentMethod?.name ?? ""
    }

    /// Email where user sends Zelle funds. Must be the address that can receive funds (Zelle only).
    var zelleDepositEmail: String {
        "zellepay@uexapp.com"
    }

    /// For Zelle, the email to display on confirm screen (same as zelleDepositEmail).
    var zelleSelectedMethodDisplay: String? {
        guard selectedDepositPaymentMethod != nil, isZelleDepositMethod(selectedDepositPaymentMethod) else { return nil }
        return zelleDepositEmail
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

    /// Returns generated receipt PDF URL for presenting receipt screen; nil on failure.
    func receiptPDFURL() -> URL? {
        let code = selectedCurrency?.code ?? "USD"
        let amountPart = totalText.split(separator: " ", maxSplits: 1).dropFirst().joined().trimmingCharacters(in: .whitespaces)
        let total = amountPart.isEmpty ? amountText : String(amountPart)
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        let tx = TxModel(
            uuid: "DEP-\(Int(Date().timeIntervalSince1970))",
            createdAt: formatter.string(from: Date()),
            currencyCode: code,
            status: "success",
            total: total.isEmpty ? "0" : total
        )
        let metadata: [(title: String, value: String)] = [
            ("Type", "Deposit"),
        ]
        return TransactionPDFManager.generateTransactionPDF(tx: tx, metadata: metadata)
    }

    /// Generates receipt PDF and sets receiptItem for the view to present; shows error toast on failure.
    func openReceipt() {
        guard let url = receiptPDFURL() else {
            ToastManager.shared.show(type: .error, message: "Failed to generate receipt.")
            return
        }
        receiptItem = ReceiptPDFItem(url: url)
    }

    /// Opens receipt screen (view should present ReceiptPDFView when receiptPDFURL() is non-nil).
    func generateAndShowPDF() {
        _ = receiptPDFURL()
    }

    func setMaxAmount() {
        guard let currencyId = selectedCurrency?.currencyId else {
            amountText = "0"
            return
        }
        amountText = balanceByCurrencyId[currencyId] ?? "0"
    }

    /// Loads deposit payment methods from POST /api/v3/deposit/payment-methods for the selected currency (Visa/Mastercard, Paypal, Zelle, Wire Transfer).
    /// When force and cache exists (from loadCurrencies), uses cache so list is never empty and we avoid duplicate/rate-limited calls.
    /// - Parameter setPreference: when true, sets selected from API preference or first; when false, leaves selection unchanged.
    func loadPaymentMethods(force: Bool = false, setPreference: Bool = true) async {
        guard let currencyId = selectedCurrency?.currencyId else { return }
        guard !isPaymentMethodsLoading else { return }
        guard force || availableDepositPaymentMethods.isEmpty else { return }

        let now = Date()
        if lastLoadPaymentMethodsCurrencyId == currencyId,
           let last = lastLoadPaymentMethodsTime,
           now.timeIntervalSince(last) < Self.minIntervalPaymentMethods {
            return
        }

        isPaymentMethodsLoading = true
        defer { isPaymentMethodsLoading = false }
        let previousSelection = selectedDepositPaymentMethod
        availableDepositPaymentMethods = []
        if setPreference {
            selectedDepositPaymentMethod = nil
            wireTransferTypes = []
            selectedWireTransferType = nil
        }

        if force, let cachedList = depositPaymentMethodsByCurrency[currencyId], !cachedList.isEmpty {
            lastLoadPaymentMethodsTime = Date()
            lastLoadPaymentMethodsCurrencyId = currencyId
            let sortedList = cachedList.sorted(by: { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending })
            availableDepositPaymentMethods = sortedList
            if setPreference {
                selectedDepositPaymentMethod = sortedList.first
            } else if let cur = selectedDepositPaymentMethod, !sortedList.contains(where: { $0.id == cur.id }) {
                selectedDepositPaymentMethod = nil
                wireTransferTypes = []
                selectedWireTransferType = nil
            }
            if isWireTransferDepositMethod(selectedDepositPaymentMethod) {
                    await loadWireTransferTypes()
                }
            if availableCountries.isEmpty, let countriesResponse = try? await api.getCountries() {
                availableCountries = countriesResponse.data ?? []
            }
            return
        }

        do {
            let response = try await api.getDepositPaymentMethods(currencyId: currencyId)
            lastLoadPaymentMethodsTime = Date()
            lastLoadPaymentMethodsCurrencyId = currencyId
            guard let methods = response.data?.paymentMethods else { return }
            let list = Array(methods.values).sorted(by: { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending })
            availableDepositPaymentMethods = list
            depositPaymentMethodsByCurrency[currencyId] = list

            if setPreference {
                let stillInList = previousSelection.flatMap { cur in list.first(where: { $0.id == cur.id }) }
                if let keep = stillInList {
                    selectedDepositPaymentMethod = keep
                } else if let pref = response.data?.preference, let prefId = Int(pref),
                          let preferred = list.first(where: { $0.id == prefId }) {
                    selectedDepositPaymentMethod = preferred
                }
                if selectedDepositPaymentMethod == nil, let first = list.first {
                    selectedDepositPaymentMethod = first
                }
                if isWireTransferDepositMethod(selectedDepositPaymentMethod) {
                    await loadWireTransferTypes()
                }
            } else {
                if let cur = selectedDepositPaymentMethod, !list.contains(where: { $0.id == cur.id }) {
                    selectedDepositPaymentMethod = nil
                    wireTransferTypes = []
                    selectedWireTransferType = nil
                } else if isWireTransferDepositMethod(selectedDepositPaymentMethod) {
                    await loadWireTransferTypes()
                }
            }

            if availableCountries.isEmpty {
                let countriesResponse = try? await api.getCountries()
                availableCountries = countriesResponse?.data ?? []
            }
        } catch {
            let message = APIError.userFacingMessage(from: error)
            errorMessage = message
            ToastManager.shared.show(type: .error, message: message)
        }
    }

    /// True when the deposit method is Wire Transfer (alias wiretransfer).
    func isWireTransferDepositMethod(_ method: DepositPaymentMethodItem?) -> Bool {
        guard let method else { return false }
        let a = (method.alias ?? method.name).lowercased()
        return a.contains("wire") || a.contains("wiretransfer")
    }

    /// True when the deposit method is Zelle.
    func isZelleDepositMethod(_ method: DepositPaymentMethodItem?) -> Bool {
        guard let method else { return false }
        let a = (method.alias ?? method.name).lowercased()
        return a.contains("zelle")
    }
    
    func checkIfCanDeposit() async -> (Bool, String?) {
        guard selectedDepositPaymentMethod?.id == 2 else {
            return (true, nil)
        }

        do {
            let response = try await api.getUser()

            guard response.data.verification?.isSubVerified == true else {
                return (false, "Please complete KYC Tier 2 to use this method")
            }
            guard let createdAtString = response.data.createdAt else {
                return (true, nil)
            }

            let formatter = DateFormatter()
            formatter.locale = Locale(identifier: "en_US_POSIX")
            formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
            formatter.timeZone = TimeZone(identifier: "UTC")

            guard let createdAt = formatter.date(from: createdAtString) else {
                return (true, nil)
            }

            let calendar = Calendar.current
            let eligibleDate = calendar.date(byAdding: .day, value: 30, to: createdAt) ?? createdAt
            let now = Date()

            if now >= eligibleDate {
                return (true, nil)
            }

            let remainingSeconds = eligibleDate.timeIntervalSince(now)
            let remainingDays = Int(ceil(remainingSeconds / 86_400))

            let message = "Credit card deposits will be available in \(remainingDays) days."
            return (false, message)

        } catch {
            return (true, nil)
        }
    }
    /// Default types when API fails or returns empty (so "Choose Transfer Type" screen always has a list).
    private static let defaultWireTransferTypes = ["usa_domestic", "international"]

    /// GET /api/v3/deposit/wire-transfer-types (for Wire Transfer method).
    func loadWireTransferTypes() async {
        let now = Date()
        if let last = lastWireTransferTypesTime, now.timeIntervalSince(last) < Self.minIntervalWireTransferTypes {
            return
        }
        do {
            let response = try await api.getDepositWireTransferTypes()
            lastWireTransferTypesTime = Date()
            let list = response.data?.wireTransferTypes ?? []
            wireTransferTypes = list.isEmpty ? Self.defaultWireTransferTypes : list
            if selectedWireTransferType == nil, let first = wireTransferTypes.first {
                selectedWireTransferType = first
            }
        } catch {
            lastWireTransferTypesTime = Date()
            wireTransferTypes = Self.defaultWireTransferTypes
        }
    }

    /// Possible deposit API aliases for each app payment method type (backend may use different id spaces).
    private func depositAliasForPaymentMethodType(_ type: CashPaymentMethodType) -> [String] {
        switch type {
        case .paypal: return ["paypal"]
        case .zelle: return ["zelle"]
        case .wise: return ["wise"]
        case .wire, .bank: return ["wiretransfer", "wire", "bank"]
        case .card: return ["visa", "mastercard", "card"]
        case .applePay: return ["applepay"]
        case .googlePay: return ["googlepay"]
        }
    }

    /// Loads fees for current currency, payment method, amount. Call when params change.
    func loadFeesLimit() async {
        guard let currencyId = selectedCurrency?.currencyId,
              let method = selectedDepositPaymentMethod else {
            feesLimitData = nil
            return
        }
        let amount = amountText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !amount.isEmpty, Double(amount) != nil else {
            feesLimitData = nil
            return
        }
        let key = "\(currencyId)-\(method.id)-\(amount)"
        let now = Date()
        if lastFeesLimitKey == key,
           let last = lastFeesLimitTime,
           now.timeIntervalSince(last) < Self.minIntervalFeesLimit {
            return
        }
        if lastFeesLimitKey == key, isFeesLoading {
            return
        }
        // Reserve key and mark loading immediately so concurrent duplicate calls skip before any await
        lastFeesLimitKey = key
        lastFeesLimitTime = now
        isFeesLoading = true
        defer { isFeesLoading = false }

        if depositPaymentMethodsByCurrency[currencyId] == nil {
            if let depositResponse = try? await api.getDepositPaymentMethods(currencyId: currencyId),
               let methods = depositResponse.data?.paymentMethods {
                depositPaymentMethodsByCurrency[currencyId] = Array(methods.values)
            }
        }
        let depositTypeId = method.id

        do {
            let request = DepositFeesLimitRequest(currencyId: currencyId, paymentMethodId: depositTypeId, amount: amount)
            let response = try await api.getDepositFeesLimit(request: request)
            lastFeesLimitTime = Date()
            lastFeesLimitKey = key
            feesLimitData = response.data
        } catch {
            feesLimitData = nil
            let message = APIError.userFacingMessage(from: error)
            ToastManager.shared.show(type: .error, message: message)
        }
    }

    /// Requests confirm URL and returns it for opening in WebView. Sends Bearer token via API.
    /// API expects currency_id, payment_method (deposit type id), amount, and wire_transfer_type only for Wire Transfer.
    func requestConfirmUrl() async -> URL? {
        guard let currencyId = selectedCurrency?.currencyId,
              let method = selectedDepositPaymentMethod else { return nil }
        let amount = amountText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !amount.isEmpty else { return nil }

        isConfirmUrlLoading = true
        defer { isConfirmUrlLoading = false }
        var request = DepositConfirmUrlRequest(currencyId: currencyId, paymentMethod: method.id, amount: amount, wireTransferType: nil)
        if isWireTransferDepositMethod(method), let wireType = selectedWireTransferType {
            request.wireTransferType = wireType
        }
        do {
            let response = try await api.getDepositConfirmUrl(request: request)
            let urlString = response.data?.confirmUrl?.trimmingCharacters(in: .whitespacesAndNewlines)
            guard let urlString = urlString, !urlString.isEmpty else { return nil }
            let cleaned = urlString.replacingOccurrences(of: "\\/", with: "/")
            let url = URL(string: cleaned) ?? URL(string: urlString)
            if let url {
                confirmWebViewURL = url
                return url
            }
            return nil
        } catch {
            let message = APIError.userFacingMessage(from: error)
            errorMessage = message
            ToastManager.shared.show(type: .error, message: message)
            return nil
        }
    }

    func filteredDepositPaymentMethods(searchText: String) -> [DepositPaymentMethodItem] {
        guard !searchText.isEmpty else { return availableDepositPaymentMethods }
        return availableDepositPaymentMethods.filter { method in
            method.name.localizedCaseInsensitiveContains(searchText)
                || (method.alias?.localizedCaseInsensitiveContains(searchText) ?? false)
        }
    }

    var paymentMethodsEmptyTitleText: String {
        isPaymentMethodsLoading ? "Loading..." : "No payment methods available"
    }

    var paymentMethodsEmptySubTitleText: String {
        isPaymentMethodsLoading
            ? "Please wait while we load payment methods for the selected currency."
            : "No payment methods available for this currency."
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

    /// Ensures payment methods are loaded when opening the selection screen.
    func ensurePaymentMethodsLoaded() async {
        guard selectedCurrency != nil else { return }
        guard availableDepositPaymentMethods.isEmpty else { return }
        await loadPaymentMethods(force: false, setPreference: false)
    }

    /// Display detail for a deposit method row. No email/detail shown for Zelle in choose-payment-method flow.
    func depositPaymentMethodDetail(for method: DepositPaymentMethodItem) -> String? {
        nil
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

    /// Human-readable label for wire transfer type for list and confirm header.
    func wireTransferTypeDisplayName(_ value: String) -> String {
        if value == "usa_domestic" { return "Domestic (US)" }
        if value == "international" { return "International" }
        return value.replacingOccurrences(of: "_", with: " ").capitalized
    }

    /// Subtitle for transfer type option in "Choose Transfer Type" modal.
    func wireTransferTypeSubtitle(_ value: String) -> String? {
        if value == "usa_domestic" { return "Transfer within the United States" }
        if value == "international" { return "Transfer outside the United States" }
        return nil
    }

    /// Section header on Confirm for wire details (e.g. "Domestic (US) Wire Transfer").
    var wireTransferConfirmSectionTitle: String {
        let isDomestic = selectedWireTransferType == "usa_domestic"
        return isDomestic ? "Domestic (US) Wire Transfer" : "International Wire Transfer"
    }

    /// Key-value rows for wire transfer details on Confirm. Data can be replaced by API later.
    func wireTransferDetailRows() -> [(title: String, value: String)] {
        if selectedWireTransferType == "usa_domestic" {
            return [
                ("Routing Number", "091311229"),
                ("Bank Name", "Choice Financial Group"),
                ("Bank Address", "4501 23rd Avenue S Fargo, ND 58104 US"),
                ("Recipient Name", "UEX Capital Corp"),
                ("Account Number", "202526515326"),
                ("Account Kind", "Checking"),
                ("Recipient Address", "17 State Street New York, NY 10004 US")
            ]
        }
        if selectedWireTransferType == "international" {
            return [
                ("Swift Bic Code", "CHFGUS44021"),
                ("Aba Routing Number", "091311229"),
                ("Bank Name", "Choice Financial Group"),
                ("Bank Address", "4501 23rd Avenue S Fargo, ND 58104 USA"),
                ("Beneficiary Name", "UEX Capital Corp"),
                ("Iban Account Number", "202526515326"),
                ("Beneficiary Address", "17 State Street New York, NY 10004 US")
            ]
        }
        return []
    }

    /// For confirm screen: map selected deposit method to CashPaymentMethod (title, subtitle for Zelle = user email). Wire Transfer uses wireTransferConfirmSectionTitle in the card.
    var selectedDepositMethodAsCashPaymentMethod: CashPaymentMethod? {
        guard let method = selectedDepositPaymentMethod else { return nil }
        let type = paymentMethodType(for: method) ?? .bank
        let subtitle: String? = isZelleDepositMethod(method) ? zelleDepositEmail : nil
        let title: String = isWireTransferDepositMethod(method) ? wireTransferConfirmSectionTitle : method.name
        return CashPaymentMethod(id: method.id, type: type, title: title, subtitle: subtitle, detail: nil)
    }
}

