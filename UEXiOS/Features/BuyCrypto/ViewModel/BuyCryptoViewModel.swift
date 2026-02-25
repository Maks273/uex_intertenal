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
    @Published var receiveAmount: String = ""
    @Published var receiveCryptoCode: String
    var receiveCryptoLogoUrl: URL?

    /// When opening from "Buy UEXC" (e.g. Withdraw fee banner), pass "UEXC" so the next screen preselects UEXC as the crypto to receive.
    init(preselectedReceiveCryptoCode: String? = nil) {
        self.receiveCryptoCode = preselectedReceiveCryptoCode ?? "USDT"
    }

    // MARK: - Rate
    @Published var rateText: String = "—"
    @Published var rateUpdatedText: String = ""

    // MARK: - Payment method
    @Published var selectedPaymentMethod: BuyCryptoPaymentMethodItem?
    @Published var payWithBalanceSelected: Bool = false
    @Published var usdBalanceAmount: Decimal = 0
    @Published var showPaymentMethodSheet: Bool = false

    // MARK: - Fee
    @Published var feePaymentOption: BuyCryptoFeePaymentOption = .usd
    @Published var totalFeeText: String = "—"
    @Published var totalChargedText: String = "—"
    @Published var showFeeInfoBanner: Bool = true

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
        return selectedPaymentMethod?.title ?? "Choose payment method"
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

    /// True when the crypto to receive is UEXC. When buying UEXC, we hide the "pay fee in UEXC" option.
    var isReceivingUexc: Bool {
        (selectedReceiveCurrency?.code ?? receiveCryptoCode).uppercased() == "UEXC"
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
        guard payWithBalanceSelected, hasSufficientBalanceForPayAmount else { return false }
        guard selectedPayCurrency != nil, selectedReceiveCurrency != nil else { return false }
        let amount = payAmount.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !amount.isEmpty, (Double(amount) ?? 0) > 0 else { return false }
        return !isUexcFeeInsufficient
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

    /// When paying fee in UEXC, the fee amount comes from exchange rate API (fees array), not deposit fees-limit.
    private var uexcFeeFromExchangeRate: ExchangeFee? {
        guard feePaymentOption == .uexc else { return nil }
        return exchangeRate?.fees?.first { $0.code.uppercased() == "UEXC" }
            ?? exchangeRate?.fees?.first
    }

    /// True when user chose to pay fee in UEXC but their UEXC balance is less than the fee amount.
    var isUexcFeeInsufficient: Bool {
        guard feePaymentOption == .uexc else { return false }
        guard let uexcFee = uexcFeeFromExchangeRate else { return false }
        guard let fee = parseDecimal(uexcFee.amount), fee > 0 else { return false }
        guard let uexcId = cachedUexcCurrencyId else { return false }
        let balanceStr = balanceByCurrencyId[uexcId]?.trimmingCharacters(in: .whitespacesAndNewlines)
        let balance = parseDecimal(balanceStr) ?? 0
        return balance < fee
    }

    /// Can proceed to Review order: payment method (or balance), amount, rate/fees loaded; not when UEXC fee insufficient.
    var isReviewOrderEnabled: Bool {
        guard !isUexcFeeInsufficient else { return false }
        guard selectedPayCurrency != nil, selectedReceiveCurrency != nil else { return false }
        let amount = payAmount.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !amount.isEmpty, (Double(amount) ?? 0) > 0 else { return false }
        if payWithBalanceSelected { return hasBalanceForSelectedPayCurrency }
        guard selectedPaymentMethod != nil, selectedPaymentMethod?.depositMethodId != nil else { return false }
        return true
    }

    var paymentMethodLabel: String {
        if payWithBalanceSelected { return "USD Balance" }
        return selectedPaymentMethod?.title ?? "—"
    }

    var paymentMethodDetailLabel: String {
        if payWithBalanceSelected { return "Balance" }
        return selectedPaymentMethod?.subtitle ?? ""
    }

    var rateLockText: String { "00:27" }

    // MARK: - Load balances (for MAX = full balance of selected currency)
    func loadBalances() async {
        guard let api = api else { return }
        do {
            let response = try await api.getBalances()
            let list = response.data ?? []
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
            let all = response.data ?? []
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
                    if m.code.uppercased() == "UEXC" {
                        feePaymentOption = .usd
                    }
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
        guard let api = api,
              let currencyId = selectedPayCurrency?.currencyId else {
            feesLimitData = nil
            totalFeeText = "—"
            totalChargedText = "—"
            return
        }
        let methodId = selectedPaymentMethod?.depositMethodId
            ?? (payWithBalanceSelected ? apiPaymentMethods.first?.depositMethodId : nil)
        guard let methodId = methodId else {
            feesLimitData = nil
            totalFeeText = "—"
            totalChargedText = "—"
            return
        }
        let amount = payAmount.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !amount.isEmpty, Double(amount) != nil else {
            feesLimitData = nil
            totalFeeText = "—"
            totalChargedText = "—"
            return
        }
        isFeesLoading = true
        defer { isFeesLoading = false }
        do {
            let request = DepositFeesLimitRequest(currencyId: currencyId, paymentMethodId: methodId, amount: amount, feeOtherCurrency: feePaymentOption == .uexc)
            let response = try await api.getDepositFeesLimit(request: request)
            feesLimitData = response.data
            if let data = response.data {
                if feePaymentOption == .uexc {
                    // UEXC fee amount comes from exchange rate API (fees array), not deposit fees-limit (which is USD).
                    if let uexcFee = uexcFeeFromExchangeRate {
                        totalFeeText = "UEXC \(uexcFee.amount.formattedDecimalCompact(usesGroupingSeparator: true))"
                    } else {
                        totalFeeText = "UEXC —"
                    }
                    let payCode = selectedPayCurrency?.code ?? "USD"
                    let principalAmount = data.formattedAmount ?? data.amount ?? amount
                    totalChargedText = "\(payCode) \(principalAmount)"
                } else {
                    totalFeeText = data.formattedTotalFees.map { "\(data.currencySymbol ?? "")\($0)" } ?? totalFeeText
                    totalChargedText = data.formattedTotalAmount.map { "\(data.currencySymbol ?? "")\($0)" } ?? totalChargedText
                }
            }
        } catch {
            feesLimitData = nil
            totalFeeText = "—"
            totalChargedText = "—"
            ToastManager.shared.show(type: .error, message: APIError.userFacingMessage(from: error))
        }
    }

    // MARK: - Load exchange rate (fiat → crypto)
    func loadExchangeRate() async {
        guard let api = api,
              let from = selectedPayCurrency?.currencyId,
              let to = selectedReceiveCurrency?.id else {
            exchangeRate = nil
            receiveAmount = ""
            return
        }
        let amount = payAmount.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !amount.isEmpty, (Double(amount) ?? 0) > 0 else {
            exchangeRate = nil
            receiveAmount = ""
            return
        }
        isRateLoading = true
        defer { isRateLoading = false }
        do {
            let request = ExchangeRateRequest(from: from, to: to, amount: amount, feeOtherCurrency: feePaymentOption == .uexc)
            let response = try await api.getExchangeRate(request: request)
            exchangeRate = response.data
            receiveAmount = response.data.convert
            rateText = "1 \(selectedPayCurrency?.code ?? "") = \(response.data.rate) \(selectedReceiveCurrency?.code ?? "")"
            rateUpdatedText = "Updated just now"
            if feePaymentOption == .uexc, let uexc = response.data.fees?.first(where: { $0.code.uppercased() == "UEXC" }) ?? response.data.fees?.first {
                totalFeeText = "UEXC \(uexc.amount.formattedDecimalCompact(usesGroupingSeparator: true))"
            }
        } catch {
            exchangeRate = nil
            receiveAmount = ""
            ToastManager.shared.show(type: .error, message: APIError.userFacingMessage(from: error))
        }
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

    /// Call after WebView payment success: run exchange (fiat → crypto) then show complete.
    func executeExchangeAfterDeposit() async {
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
                feeOtherCurrency: feePaymentOption == .uexc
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
        if currency.code.uppercased() == "UEXC" {
            feePaymentOption = .usd
        }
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

    func dismissFeeInfoBanner() { showFeeInfoBanner = false }
    func toggleFeePayment(to option: BuyCryptoFeePaymentOption) { feePaymentOption = option }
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
