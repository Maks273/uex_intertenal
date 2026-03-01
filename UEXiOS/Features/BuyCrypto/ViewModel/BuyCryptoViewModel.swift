//
//  BuyCryptoViewModel.swift
//  UEXiOS
//

import Foundation
import Combine

final class BuyCryptoViewModel: ObservableObject {
    var api: APIManagerProtocol?
    
    // MARK: - You pay / You receive
    @Published var payAmount: String = ""
    @Published var payCurrency: String = "USD"
    @Published private(set) var receiveAmount: String = ""
    @Published var receiveCryptoCode: String
    var receiveCryptoLogoUrl: URL?
    
    /// When opening from "Buy UEXC" (e.g. Withdraw fee banner), pass "UEXC" so the next screen preselects UEXC as the crypto to receive.
    init(preselectedReceiveCryptoCode: String? = nil) {
        self.receiveCryptoCode = preselectedReceiveCryptoCode ?? "USDT"
    }
    
    // MARK: - Rate
    @Published private(set) var rateText: String = "—"
    @Published var rateUpdatedText: String = ""
    
    // MARK: - Payment method
    @Published var selectedPaymentMethod: BuyCryptoPaymentMethodItem?
    @Published var payWithBalanceSelected: Bool = false
    @Published var usdBalanceAmount: Decimal = 0
    @Published var showPaymentMethodSheet: Bool = false
    @Published private(set) var selectedFeePayment: FeePaymentOption = .fiat
    
    // MARK: - Fee (always paid in the currency being bought)
    @Published private(set) var depositFeeText: String = "N/A"
    @Published private(set) var totalChargedText: String = "N/A"
    
    // MARK: - Navigation
    @Published var step: BuyCryptoStep = .input
    
    // MARK: - API state (Buy Crypto = deposit + exchange)
    @Published private(set) var payCurrencies: [CurrencyOption] = []
    @Published private(set) var receiveCurrencies: [ExchangeCurrency] = []
    @Published private(set) var apiPaymentMethods: [BuyCryptoPaymentMethodItem] = []
    @Published var selectedPayCurrency: CurrencyOption?
    @Published var selectedReceiveCurrency: ExchangeCurrency?
    @Published private(set) var feesLimitData: DepositFeesLimitData?
    @Published private(set) var exchangeRate: ExchangeRateResponse?
    @Published private(set) var isPayCurrenciesLoading = false
    @Published private(set) var isReceiveCurrenciesLoading = false
    @Published private(set) var isPaymentMethodsLoading = false
    @Published private(set) var isFeesLoading = false
    @Published private(set) var isRateLoading = false
    @Published private(set) var isConfirmUrlLoading = false
    @Published private(set) var isExchangeExecuting = false
    /// When set, present WebView for deposit; on success run exchange then clear.
    @Published var confirmWebViewURL: URL?
    /// Fiat currency ids from deposit init (used to filter exchange list to crypto only).
    private var fiatCurrencyIds: Set<Int> = []
    /// UEXC logo and id cached from exchange list (for fee banners / balance check); UEXC is excluded from receive list.
    private var cachedUexcLogoUrl: URL?
    private var cachedUexcCurrencyId: Int?
    /// Balance per currencyId from GET /api/balances (for MAX = full balance).
    @Published private(set) var balanceByCurrencyId: [Int: String] = [:]
    /// Estimated fee (e.g. percentage or formatted) per deposit method id for sheet display.
    @Published private(set) var estimatedFeeByMethodId: [Int: String] = [:]
    @Published var showTwoFactorOverlay: Bool = false
    
    /// Payment methods for sheet: from API (instant-only) when available, else mock.
    var paymentMethodItems: [BuyCryptoPaymentMethodItem] {
        if let _ = api, !apiPaymentMethods.isEmpty {
            return apiPaymentMethods
        }
        return [
            BuyCryptoPaymentMethodItem(id: "card", title: "Bank Card", subtitle: "Visa/Mastercard", feeText: "0.8 USD"),
            BuyCryptoPaymentMethodItem(id: "paypal", title: "PayPal", subtitle: nil, feeText: "0.8 USD"),
            BuyCryptoPaymentMethodItem(id: "stripe", title: "Stripe", subtitle: nil, feeText: "—")
        ]
    }
    
    var selectedPaymentMethodTitle: String {
        if payWithBalanceSelected { return "\(selectedPayCurrency?.code ?? payCurrency) Balance" }
        return selectedPaymentMethod?.title ?? "Payment method"
    }
    
    var youPaySummaryText: String {
        let code = selectedPayCurrency?.code ?? payCurrency
        return "\(code) \(payAmount)"
    }
    
    var youReceiveSummaryText: String {
        "\(receiveAmount) \(receiveCryptoCode)"
    }
    
    var minMaxHintText: String {
        guard let data = feesLimitData, let min = data.min, let max = data.max else { return "Min $20 - Max $5,000" }
        return "Min \(min) - Max \(max)"
    }
    
    var usdBalanceDisplayText: String {
        if usdBalanceAmount <= 0 { return "$0.00 available" }
        return "\(usdBalanceAmount) USD available"
    }
    
    var hasUsdBalance: Bool { usdBalanceAmount > 0 }
    
    var feeOptions: [FeeOptionItem] {
        return [
            FeeOptionItem(id: FeePaymentOption.uexc.id, title: FeePaymentOption.uexc.title(), isSelected: selectedFeePayment == .uexc, onSelect: { [weak self] in
                self?.selectedFeePayment = .uexc
                Task {
                    await self?.loadFeesLimit()
                }
            }),
            FeeOptionItem(id: FeePaymentOption.fiat.id, title: FeePaymentOption.fiat.title(fiatCode: payCurrency), isSelected: selectedFeePayment == .fiat, onSelect: { [weak self] in
                self?.selectedFeePayment = .fiat
                Task {
                    await self?.loadFeesLimit()
                }
            })
        ]
    }
    
    var isFeeOptionsEnabled: Bool {
        feesLimitData != nil
    }
    
    var feeBannerState: FeeBannerState {
        if selectedFeePayment == .fiat {
            return .savings
        }
        let items = feeDisplayItems
        let hasUexc = items.contains { $0.code.uppercased() == "UEXC" }
        let hasOther = items.contains { $0.code.uppercased() != "UEXC" }
        if hasUexc && hasOther { return .partialUexc }
        if hasUexc { return .none }
        return .needUexc
    }
    
    var feeDisplayItems: [FeeDisplay] {
        return []
        //        (feesLimitData?.feeOtherCurrency ?? []).map { item in
        //            FeeDisplay(
        //                code: item.code,
        //                formattedAmount: item.amount.formattedDecimal()
        //            )
        //        }
    }
    
    var exchangeFeeDisplay: String {
        guard let exchangeRate else { return "N/A" }
        return exchangeRate.commission.formattedDecimal(precision: selectedReceiveCurrency?.decimal ?? 8)
    }
    
    /// Currency id used for balance lookup: selected pay currency, or first matching by code (e.g. "USD").
    private var effectivePayCurrencyId: Int? {
        selectedPayCurrency?.currencyId
        ?? payCurrencies.first(where: { $0.code == payCurrency })?.currencyId
    }
    
    /// Balance of the selected pay currency (for "Pay with balance" in sheet).
    var balanceForSelectedPayCurrencyDisplayText: String {
        let code = selectedPayCurrency?.code ?? payCurrency
        guard let cid = effectivePayCurrencyId else { return "0 \(code) available" }
        let raw = balanceByCurrencyId[cid]?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "0"
        if raw.isEmpty { return "0 \(code) available" }
        if let amount = parseDecimal(raw), amount <= 0 { return "0 \(code) available" }
        return "\(raw) \(code) available"
    }
    
    var hasBalanceForSelectedPayCurrency: Bool {
        guard let cid = effectivePayCurrencyId,
              let raw = balanceByCurrencyId[cid]?.trimmingCharacters(in: .whitespacesAndNewlines),
              !raw.isEmpty,
              let amount = parseDecimal(raw) else { return false }
        return amount > 0
    }
    
    /// True when pay-with-balance is selected and balance is at least the entered pay amount (so we can execute exchange).
    var hasSufficientBalanceForPayAmount: Bool {
        guard payWithBalanceSelected,
              let cid = effectivePayCurrencyId,
              let balanceDecimal = balanceByCurrencyId[cid].flatMap({ parseDecimal($0) }),
              let amountDecimal = parseDecimal(payAmount.trimmingCharacters(in: .whitespacesAndNewlines)),
              amountDecimal > 0 else { return false }
        return balanceDecimal >= amountDecimal
    }
    
    /// True when user chose Pay with balance and we can run the exchange immediately (sufficient balance, amount/receive set).
    var canExecuteExchangeWithBalance: Bool {
        guard payWithBalanceSelected else {
            ToastManager.shared.show(
                type: .error,
                message: "Please select balance as payment method."
            )
            return false
        }
        
        guard hasSufficientBalanceForPayAmount else {
            ToastManager.shared.show(
                type: .error,
                message: "Insufficient balance to complete this exchange."
            )
            return false
        }
        
        guard selectedPayCurrency != nil else {
            ToastManager.shared.show(
                type: .error,
                message: "Please select the currency you want to pay with."
            )
            return false
        }
        
        guard selectedReceiveCurrency != nil else {
            ToastManager.shared.show(
                type: .error,
                message: "Please select the currency you want to receive."
            )
            return false
        }
        
        let amount = payAmount.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard !amount.isEmpty else {
            ToastManager.shared.show(
                type: .error,
                message: "Please enter an amount."
            )
            return false
        }
        
        guard (Double(amount) ?? 0) > 0 else {
            ToastManager.shared.show(
                type: .error,
                message: "Amount must be greater than 0."
            )
            return false
        }
        return true
    }
    
    /// Fee text for sheet row (estimated % or formatted fee); falls back to item.feeText.
    func feeTextForPaymentMethod(_ item: BuyCryptoPaymentMethodItem) -> String {
        guard let mid = item.depositMethodId else { return item.feeText }
        return estimatedFeeByMethodId[mid] ?? item.feeText
    }
    
    /// Logo URL for selected pay currency (for display in field).
    var payCurrencyLogoUrl: URL? {
        selectedPayCurrency?.logo.flatMap { ImageManager.shared.imageUrl(for: $0) }
    }
    
    /// UEXC logo URL for fee banners (cached from exchange list; UEXC is not in receive list).
    var uexcLogoUrl: URL? { cachedUexcLogoUrl }
    
    /// Can proceed to Review order: payment method (or balance), amount, rate/fees loaded.
    var isReviewOrderEnabled: Bool {
        guard !isFeesLoading else { return false }
        if payWithBalanceSelected {
            return canExecuteExchangeWithBalance
        }
        guard selectedPayCurrency != nil, selectedReceiveCurrency != nil else { return false }
        let amount = payAmount.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !amount.isEmpty, (Double(amount) ?? 0) > 0 else { return false }
        if payWithBalanceSelected { return hasBalanceForSelectedPayCurrency }
        guard selectedPaymentMethod != nil, selectedPaymentMethod?.depositMethodId != nil else { return false }
        return true
    }
    
    var paymentMethodLabel: String {
        if payWithBalanceSelected {
            if let cid = effectivePayCurrencyId, let balanceDecimal = balanceByCurrencyId[cid].flatMap({ parseDecimal($0) }) {
                let displayAmount = "\(balanceDecimal)".formattedDecimal(precision: 8)
                return "\(selectedPayCurrency?.name ?? "") Balance: \(displayAmount)"
            }
            return "Balance"
        }
        return selectedPaymentMethod?.title ?? "—"
    }
    
    var paymentMethodDetailLabel: String {
        if payWithBalanceSelected { return "Balance" }
        return selectedPaymentMethod?.subtitle ?? ""
    }
    
    // MARK: - Load balances (for MAX = full balance of selected currency)
    func loadBalances() async {
        guard let api = api else { return }
        do {
            let response = try await api.getBalances()
            let list = response.data
            balanceByCurrencyId = Dictionary(uniqueKeysWithValues: list.map { ($0.currencyId, $0.balance) })
        } catch {
            balanceByCurrencyId = [:]
        }
    }
    
    // MARK: - Load pay currencies (fiat from deposit init, logos from getCurrencies)
    func loadPayCurrencies() async {
        guard let api = api else { return }
        isPayCurrenciesLoading = true
        defer { isPayCurrenciesLoading = false }
        do {
            let response = try await api.getDepositInit()
            guard let list = response.data?.activeCurrencyList, !list.isEmpty else { return }
            let fiatOnly = list.filter { ($0.type ?? "").lowercased() == "fiat" }
            let source = fiatOnly.isEmpty ? list : fiatOnly
            fiatCurrencyIds = Set(source.map(\.id))
            var detailsById: [Int: CurrencyDetail] = [:]
            if let currenciesRes = try? await api.getCurrencies() {
                let details = currenciesRes.data
                detailsById = Dictionary(uniqueKeysWithValues: details.map { ($0.id, $0) })
            }
            payCurrencies = source.map { item in
                let detail = detailsById[item.id]
                return CurrencyOption(id: UUID(), code: item.code, name: item.code, currencyId: item.id, logo: detail?.logo)
            }
            if selectedPayCurrency == nil, let first = payCurrencies.first {
                selectedPayCurrency = first
                payCurrency = first.code
            }
        } catch {
            payCurrencies = []
        }
    }
    
    // MARK: - Load receive currencies (crypto from exchange list, exclude fiat)
    func loadReceiveCurrencies() async {
        guard let api = api else { return }
        isReceiveCurrenciesLoading = true
        defer { isReceiveCurrenciesLoading = false }
        do {
            let response = try await api.getExchangeCurrencies()
            let all = response.data
            cachedUexcLogoUrl = all.first(where: { $0.code.uppercased() == "UEXC" })?.logoUrl
            cachedUexcCurrencyId = all.first(where: { $0.code.uppercased() == "UEXC" })?.id
            let base = fiatCurrencyIds.isEmpty
            ? all
            : all.filter { !fiatCurrencyIds.contains($0.id) }
            let excludedCodes: Set<String> = ["UEXC", "$UEX"]
            let crypto = base.filter { !excludedCodes.contains($0.code.uppercased()) }
            receiveCurrencies = crypto
            let needsSelection = selectedReceiveCurrency == nil
            || (selectedReceiveCurrency != nil && excludedCodes.contains(selectedReceiveCurrency!.code.uppercased()))
            if needsSelection {
                let preselected = excludedCodes.contains(receiveCryptoCode.uppercased()) ? nil : receiveCryptoCode
                let match = crypto.first(where: { $0.code == preselected })
                ?? crypto.first(where: { $0.code == "USDT" })
                ?? crypto.first
                if let m = match {
                    selectedReceiveCurrency = m
                    receiveCryptoCode = m.code
                    receiveCryptoLogoUrl = m.logoUrl
                }
            }
        } catch {
            receiveCurrencies = []
        }
    }
    
    // MARK: - Load payment methods (deposit payment-methods filtered to Stripe, PayPal, card only)
    func loadPaymentMethods() async {
        guard let api = api, let currencyId = selectedPayCurrency?.currencyId else { return }
        isPaymentMethodsLoading = true
        defer { isPaymentMethodsLoading = false }
        do {
            let response = try await api.getDepositPaymentMethods(currencyId: currencyId)
            guard let methods = response.data?.paymentMethods else {
                apiPaymentMethods = []
                return
            }
            let instant = methods.values.filter { BuyCryptoInstantPaymentAlias.isInstant(alias: $0.alias) }
            apiPaymentMethods = instant.map { item in
                BuyCryptoPaymentMethodItem(
                    id: "\(item.id)",
                    title: item.name,
                    subtitle: item.alias?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false ? item.alias : nil,
                    feeText: "—",
                    depositMethodId: item.id
                )
            }
            if let cur = selectedPaymentMethod, !apiPaymentMethods.contains(where: { $0.depositMethodId == cur.depositMethodId }) {
                selectedPaymentMethod = nil
            }
        } catch {
            apiPaymentMethods = []
            ToastManager.shared.show(type: .error, message: APIError.userFacingMessage(from: error))
        }
    }
    
    /// Load estimated fee (e.g. %) per payment method for sheet display; uses probe amount if payAmount empty.
    func loadEstimatedFeesForPaymentMethods() async {
        guard let api = api, let currencyId = selectedPayCurrency?.currencyId else {
            estimatedFeeByMethodId = [:]
            return
        }
        let probeAmount = payAmount.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "100" : payAmount.trimmingCharacters(in: .whitespacesAndNewlines)
        var result: [Int: String] = [:]
        for item in apiPaymentMethods {
            guard let methodId = item.depositMethodId else { continue }
            do {
                let request = DepositFeesLimitRequest(currencyId: currencyId, paymentMethodId: methodId, amount: probeAmount)
                let response = try await api.getDepositFeesLimit(request: request)
                if let data = response.data {
                    let text: String = data.formattedFeesPercentage ?? data.feesPercentage
                    ?? (data.formattedTotalFees.flatMap { f in data.currencySymbol.map { "\($0)\(f)" } })
                    ?? data.feesFixed ?? "—"
                    result[methodId] = text
                }
            } catch {
                result[methodId] = "—"
            }
        }
        estimatedFeeByMethodId = result
    }
    
    // MARK: - Load fees (deposit fees-limit)
    /// Uses selected payment method, or when "Pay with balance" is selected, the first available deposit method (for fee/limit display and UEXC insufficient check).
    func loadFeesLimit() async {
        guard let api = api, let currencyId = selectedPayCurrency?.currencyId else {
            feesLimitData = nil
            depositFeeText = "N/A"
            totalChargedText = "N/A"
            return
        }
        let methodId = selectedPaymentMethod?.depositMethodId
        ?? (payWithBalanceSelected ? apiPaymentMethods.first?.depositMethodId : nil)
        guard let methodId = methodId else {
            feesLimitData = nil
            depositFeeText = "N/A"
            totalChargedText = "N/A"
            return
        }
        let amount = payAmount.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !amount.isEmpty, Double(amount) != nil else {
            feesLimitData = nil
            depositFeeText = "N/A"
            totalChargedText = "N/A"
            return
        }
        isFeesLoading = true
        depositFeeText = "Loading"
        totalChargedText = "Loading"
        rateText = "Loading"
        defer { isFeesLoading = false }
        do {
            let request = DepositFeesLimitRequest(currencyId: currencyId, paymentMethodId: methodId, amount: amount, feeOtherCurrency: false)
            feesLimitData = try await api.getDepositFeesLimit(request: request).data
            exchangeRate = try await loadExchangeRate()
            
            if let data = feesLimitData {
                depositFeeText = (data.formattedTotalFees.map { "\(data.currencySymbol ?? "")\($0)" } ?? depositFeeText).formattedDecimal(precision: 6, usesGroupingSeparator: false, style: .fixed)
                totalChargedText = (data.formattedTotalAmount.map { "\(data.currencySymbol ?? "")\($0)" } ?? totalChargedText).formattedDecimal(precision: 6, usesGroupingSeparator: false, style: .fixed)
            }
            
            if let exchangeRate {
                let payCode = selectedPayCurrency?.code ?? ""
                let toCode = selectedReceiveCurrency?.code ?? ""
                receiveAmount = exchangeRate.convert.formattedDecimal(precision: selectedPayCurrency?.decimal ?? 8, usesGroupingSeparator: false)
                rateText = "Rate: 1 \(payCode) = \(exchangeRate.rate.formattedDecimal(precision: selectedPayCurrency?.decimal ?? 8, usesGroupingSeparator: false)) \(toCode)"
            } else {
                exchangeRate = nil
                receiveAmount = ""
            }
        } catch {
            exchangeRate = nil
            receiveAmount = ""
            feesLimitData = nil
            depositFeeText = "N/A"
            totalChargedText = "N/A"
            ToastManager.shared.show(type: .error, message: APIError.userFacingMessage(from: error))
        }
    }
    
    // MARK: - Load exchange rate (fiat → crypto)
    private func loadExchangeRate() async throws -> ExchangeRateResponse? {
        guard let api = api,
              let from = selectedPayCurrency?.currencyId,
              let to = selectedReceiveCurrency?.id else {
            return nil
        }
        let amount = payAmount.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !amount.isEmpty, (Double(amount) ?? 0) > 0 else {
            return nil
        }
        await MainActor.run { isRateLoading = true }
        defer {
            Task { @MainActor in
                isRateLoading = false
            }
        }
        let request = ExchangeRateRequest(from: from, to: to, amount: amount, feeOtherCurrency: false)
        return try await api.getExchangeRate(request: request).data
    }
    
    // MARK: - Request deposit confirm URL (opens WebView)
    func requestConfirmUrl() async {
        guard let api = api,
              let currencyId = selectedPayCurrency?.currencyId,
              let methodId = selectedPaymentMethod?.depositMethodId else { return }
        let amount = payAmount.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !amount.isEmpty else { return }
        isConfirmUrlLoading = true
        defer { isConfirmUrlLoading = false }
        do {
            let request = DepositConfirmUrlRequest(currencyId: currencyId, paymentMethod: methodId, amount: amount, wireTransferType: nil)
            let response = try await api.getDepositConfirmUrl(request: request)
            guard let urlString = response.data?.confirmUrl?.trimmingCharacters(in: .whitespacesAndNewlines), !urlString.isEmpty else {
                ToastManager.shared.show(type: .error, message: "Could not get payment link.")
                return
            }
            let cleaned = urlString.replacingOccurrences(of: "\\/", with: "/")
            if let url = URL(string: cleaned) ?? URL(string: urlString) {
                confirmWebViewURL = url
            }
        } catch {
            ToastManager.shared.show(type: .error, message: APIError.userFacingMessage(from: error))
        }
    }
    
    func proceedExchange() async {
        do {
            let response = try await api?.getUser()
            
            if response?.data.profile?.isTxn2faEnabled == true {
                showTwoFactorOverlay = true
            } else {
                await executeExchangeAfterDeposit()
            }
        } catch { }
    }
    
    /// Call after WebView payment success: run exchange (fiat → crypto) then show complete.
    func executeExchangeAfterDeposit(oneTimePassword: String? = nil) async {
        guard let api = api,
              let fromId = selectedPayCurrency?.currencyId,
              let toId = selectedReceiveCurrency?.id else { return }
        let amount = payAmount.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !amount.isEmpty else { return }
        isExchangeExecuting = true
        defer { isExchangeExecuting = false }
        do {
            let request = CreateExchangeRequest(
                from: fromId,
                to: toId,
                amount: amount,
                feeOtherCurrency: false, oneTimePassword: oneTimePassword
            )
            _ = try await api.createExchange(request: request)
            step = .complete
        } catch {
            ToastManager.shared.show(type: .error, message: APIError.userFacingMessage(from: error))
        }
    }
    
    // MARK: - Actions
    /// Set amount to full balance of selected pay currency.
    func tapMax() {
        guard let currencyId = selectedPayCurrency?.currencyId else {
            ToastManager.shared.show(type: .warning, message: "Select currency first")
            return
        }
        guard let balanceStr = balanceByCurrencyId[currencyId], !balanceStr.isEmpty else {
            ToastManager.shared.show(type: .warning, message: "No balance for selected currency")
            return
        }
        let normalized = balanceStr.replacingOccurrences(of: ",", with: "").trimmingCharacters(in: .whitespacesAndNewlines)
        guard let d = Double(normalized), d > 0 else {
            payAmount = "0"
            return
        }
        payAmount = String(format: "%.2f", d)
    }
    
    func selectPayCurrency(by exchangeCurrency: ExchangeCurrency) {
        if let match = payCurrencies.first(where: { $0.currencyId == exchangeCurrency.id }) {
            selectedPayCurrency = match
            syncDisplayFromSelection()
        }
    }
    
    func selectReceiveCurrency(_ currency: ExchangeCurrency) {
        selectedReceiveCurrency = currency
        syncDisplayFromSelection()
    }
    
    func selectPaymentMethod(_ item: BuyCryptoPaymentMethodItem) {
        selectedPaymentMethod = item
        payWithBalanceSelected = false
        showPaymentMethodSheet = false
    }
    
    func selectPayWithBalance() {
        guard hasBalanceForSelectedPayCurrency else { return }
        payWithBalanceSelected = true
        selectedPaymentMethod = nil
        showPaymentMethodSheet = false
    }
    
    func openPaymentMethodSheet() { showPaymentMethodSheet = true }
    func closePaymentMethodSheet() { showPaymentMethodSheet = false }
    func depositFundsTapped() { showPaymentMethodSheet = false }
    
    func reviewOrder() { step = .confirm }
    func backFromConfirm() { step = .input }
    
    func confirmAndPay() {
        step = .complete
    }
    
    /// Sync display currency/code from selected API options.
    func syncDisplayFromSelection() {
        if let c = selectedPayCurrency { payCurrency = c.code }
        if let c = selectedReceiveCurrency {
            receiveCryptoCode = c.code
            receiveCryptoLogoUrl = c.logoUrl
        }
    }
    
    private func parseDecimal(_ value: String?) -> Decimal? {
        guard let value = value?.trimmingCharacters(in: .whitespacesAndNewlines), !value.isEmpty else { return nil }
        let sanitized = value
            .replacingOccurrences(of: ",", with: "")
            .replacingOccurrences(of: " ", with: "")
        return Decimal(string: sanitized, locale: Locale(identifier: "en_US_POSIX"))
    }
}

enum BuyCryptoStep {
    case input
    case confirm
    case complete
}
