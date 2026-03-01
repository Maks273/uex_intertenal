//
//  ExchangeViewModel.swift
//  UEXiOS
//
//  Created by Maks Paidych on 02.12.2025.
//

import Foundation
import Combine
import UIKit

enum FeeBannerState {
    case none
    case savings
    case needUexc
    case partialUexc
}

struct PurchaseCompleteDisplay {
    let youReceivedText: String
    let totalChargedText: String
}

@MainActor class ExchangeViewModel: ObservableObject {
    // MARK: - Properties
    @Published var fromAmount: String = ""
    @Published var toAmount: String = ""
    @Published var searchText: String = ""
    @Published private(set) var currentStep: Int = 1
    @Published private(set) var availableCurrencies: [ExchangeCurrency] = []
    @Published var selectedFromCurrency: ExchangeCurrency?
    @Published var selectedToCurrency: ExchangeCurrency?
    @Published private(set) var exchangeRate: ExchangeRateResponse?
    @Published private(set) var loadingState: LoadingState = .idle
    @Published private(set) var isLoadingRate: Bool = false
    @Published private(set) var exchangeResult: CreateExchangeResponse?
    @Published var feeOtherCurrency: Bool = false // true = pay fee in UEXC, false = pay fee in "from" currency
    @Published private(set) var hasSubmittedFeedback: Bool = false
    @Published var showUexcBanner: Bool = true
    @Published var showRatingOverlay: Bool = false
    @Published var rating: Int = 0
    @Published var ratingNote: String = ""
    @Published var purchaseCompleteDisplay: PurchaseCompleteDisplay?
    @Published var showTwoFactorOverlay: Bool = false
    
    private var resolvedPdfTransactionId: Int?
    private var pendingFromCode: String?
    private var pendingToCode: String?
    private var cancellables = Set<AnyCancellable>()
    let feedbackType: Int = 2

    @Published var errorMessage: String? {
        didSet {
            if let errorMessage = errorMessage, !errorMessage.isEmpty {
                ToastManager.shared.show(type: .error, message: errorMessage)
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    self.errorMessage = nil
                }
            }
        }
    }
    
    @Published var pdfErrorMessage: String? {
        didSet {
            if let pdfErrorMessage = pdfErrorMessage, !pdfErrorMessage.isEmpty {
                ToastManager.shared.show(type: .error, message: pdfErrorMessage)
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    self.pdfErrorMessage = nil
                }
            }
        }
    }

    var title: String {
        switch currentStep {
        case 1: return "Exchange"
        case 2: return "Confirm Exchange"
        case 3: return purchaseCompleteDisplay != nil ? "Purchase Complete" : "Exchange Complete"
        default: return ""
        }
    }

    let maxSteps: Int = 3
    let api: APIManagerProtocol
    
    // MARK: - Computed Properties
    var filteredCurrencies: [ExchangeCurrency] {
        if searchText.isEmpty {
            return availableCurrencies
        }
        return availableCurrencies.filter { currency in
            currency.code.localizedCaseInsensitiveContains(searchText) ||
            currency.name.localizedCaseInsensitiveContains(searchText)
        }
    }
    
    var fromCurrencyBalance: String {
        guard let currency = selectedFromCurrency else { return "0" }
        
        if let balance = currency.balance, !balance.isEmpty, balance != "0", balance != "0.0", balance != "0.00" {
            return balance.formattedDecimal(precision: selectedFromCurrency?.decimal ?? 8)
        }
        
        return "0"
    }
    
    var toCurrencyBalance: String {
        guard let currency = selectedToCurrency else { return "0" }
        
        if let balance = currency.balance, !balance.isEmpty, balance != "0", balance != "0.0", balance != "0.00" {
            return balance.formattedDecimal(precision: selectedToCurrency?.decimal ?? 8)
        }
        
        return "0"
    }
    
    var feeCurrency: ExchangeCurrency? {
        guard let fees = exchangeRate?.fees, !fees.isEmpty else { return nil }
        if let uexcFee = fees.first(where: { $0.code == "UEXC" }) {
            return availableCurrencies.first(where: { $0.code == "UEXC" })
        }
        return availableCurrencies.first(where: { $0.code == fees.first?.code })
    }
    
    var totalFee: String {
        guard let rate = exchangeRate,
              let fromCurrency = selectedFromCurrency else { return "0" }
        
        if feeOtherCurrency, let fees = rate.fees, !fees.isEmpty {
            let fee = fees.first(where: { $0.code == "UEXC" }) ?? fees[0]
            let formattedFee = fee.amount.formattedDecimal()
            return "\(fee.code) \(formattedFee)"
        }
        
        let formattedCommission = rate.commission.formattedDecimal()
        return "\(fromCurrency.code) \(formattedCommission)"
    }

    var uexcCurrency: ExchangeCurrency? {
        availableCurrencies.first(where: { $0.code == "UEXC" })
    }

    struct FeeDisplay {
        let code: String
        let formattedAmount: String
    }

    var feeDisplayItems: [FeeDisplay] {
        guard let rate = exchangeRate else { return [] }
        let fees = rate.fees ?? []
        if fees.isEmpty {
            if !isZeroAmount(rate.commission),
               let toCode = selectedToCurrency?.code {
                return [
                    FeeDisplay(
                        code: toCode,
                        formattedAmount: formatFeeAmount(code: toCode, amount: rate.commission)
                    )
                ]
            }
            return []
        }

        let nonZeroFees = fees.filter { !isZeroAmount($0.amount) }
        let sortedFees = nonZeroFees.sorted { lhs, rhs in
            if lhs.code == "UEXC" { return true }
            if rhs.code == "UEXC" { return false }
            if let toCode = selectedToCurrency?.code {
                if lhs.code == toCode { return true }
                if rhs.code == toCode { return false }
            }
            return lhs.code.localizedCaseInsensitiveCompare(rhs.code) == .orderedAscending
        }
        return sortedFees.map { fee in
            let formattedAmount = formatFeeAmount(code: fee.code, amount: fee.amount)
            return FeeDisplay(code: fee.code, formattedAmount: formattedAmount)
        }
    }

    var totalFeeText: String {
        let items = feeDisplayItems
        guard !items.isEmpty else { return "-" }
        return items.map { "\($0.formattedAmount.formattedDecimal(precision: selectedFromCurrency?.decimal ?? 8)) \($0.code)" }.joined(separator: ", ")
    }
    
    var totalAmount: String {
        guard let fromCurrency = selectedFromCurrency else { return "0" }
        let formattedAmount = fromAmount.formattedDecimal()
        return "\(fromCurrency.code) \(formattedAmount)"
    }
    
    var formattedExchangeRate: String {
        guard let rate = exchangeRate,
              let fromCurrency = selectedFromCurrency,
              let toCurrency = selectedToCurrency else {
            return ""
        }
        let formattedRate = rate.rate.formattedDecimal(precision: selectedToCurrency?.decimal ?? 8, usesGroupingSeparator: false)
        return "1 \(fromCurrency.code) = \(toCurrency.code) \(formattedRate)"
    }

    var exchangedAmountText: String {
        guard let fromCurrency = selectedFromCurrency else { return "" }
        let formattedFrom = fromAmount.formattedDecimal(precision: selectedFromCurrency?.decimal ?? 8)
        return "\(formattedFrom) \(fromCurrency.code)"
    }

    var gettingAmountText: String {
        guard let toCurrency = selectedToCurrency else { return "" }
        let formattedTo = toAmount.formattedDecimal(precision: selectedToCurrency?.decimal ?? 8)
        return "\(formattedTo) \(toCurrency.code)"
    }
    
    var canProceed: Bool {
        selectedFromCurrency != nil &&
        selectedToCurrency != nil &&
        !fromAmount.isEmpty &&
        exchangeRate != nil
    }

    // MARK: - Initialization
    /// - Parameter preselectedFromCurrencyCode: Currency code (e.g. "USD", "USDT", "XAU") to preselect as "from" when opening Exchange from wallet detail. Applied after currencies are loaded.
    init(api: APIManagerProtocol, preselectedFromCurrencyCode: String? = nil) {
        self.api = api
        self.pendingFromCode = preselectedFromCurrencyCode
        
        $selectedFromCurrency
            .removeDuplicates(by: { $0?.id == $1?.id })
            .sink { [weak self] currency in
                guard let self, let currency else { return }
                self.handleSelectedFromCurrency(currency)
            }
            .store(in: &cancellables)
        
        $selectedToCurrency
            .removeDuplicates(by: { $0?.id == $1?.id })
            .sink { [weak self] currency in
                guard let self, let currency else { return }
                self.handleSelectedToCurrency(currency)
            }
            .store(in: &cancellables)
    }
    
    // MARK: - API Methods
    func loadCurrencies(retrying: Bool = false) async {
        guard loadingState != .loading else { return }
        loadingState = .loading

        do {
            let (currencies, balances) = try await AsyncRetryHelper.withRetryOnce {
                async let c = api.getExchangeCurrencies()
                async let b = api.getBalances()
                return try await (c, b)
            }
            let balanceMap = Dictionary(uniqueKeysWithValues: balances.data.map { ($0.currencyId, $0) })
            availableCurrencies = currencies.data.filter({ $0.isBase == true }).map { currency in
                if let balance = balanceMap[currency.id] {
                    return ExchangeCurrency(
                        id: currency.id,
                        code: currency.code,
                        name: currency.name,
                        symbol: currency.symbol,
                        logo: currency.logo,
                        decimal: currency.decimal,
                        balance: balance.balance,
                        balanceUsd: balance.balanceUsd,
                        isBase: currency.isBase
                    )
                } else {
                    return currency
                }
            }
            #if DEBUG
            for currency in availableCurrencies.prefix(5) {
                print("Currency: \(currency.code), Balance: \(currency.balance ?? "nil"), BalanceUSD: \(currency.balanceUsd ?? "nil")")
            }
            #endif
            if let fromCurrency = selectedFromCurrency,
               let updatedFrom = availableCurrencies.first(where: { $0.id == fromCurrency.id }) {
                selectedFromCurrency = updatedFrom
            }
            if let toCurrency = selectedToCurrency,
               let updatedTo = availableCurrencies.first(where: { $0.id == toCurrency.id }) {
                selectedToCurrency = updatedTo
            }
            applyPendingSelections()
            if selectedFromCurrency == nil {
                if let usd = availableCurrencies.first(where: { $0.code == "USD" }) {
                    selectedFromCurrency = usd
                }
            }
            if selectedToCurrency == nil {
                if let btc = availableCurrencies.first(where: { $0.code == "BTC" }) {
                    selectedToCurrency = btc
                }
            }
            loadingState = .success
        } catch {
            loadingState = .failure
            ToastManager.shared.show(type: .error, message: APIError.userFacingMessage(from: error))
        }
    }
    
    func selectFromCurrency(_ currency: ExchangeCurrency) {
        selectedFromCurrency = currency
    }
    
    func selectToCurrency(_ currency: ExchangeCurrency) {
        selectedToCurrency = currency
    }

    private func handleSelectedFromCurrency(_ currency: ExchangeCurrency) {
        fromAmount = ""
        toAmount = ""
        exchangeRate = nil
        
        if selectedToCurrency?.id == currency.id {
            selectedToCurrency = nil
        }
    }

    private func handleSelectedToCurrency(_ currency: ExchangeCurrency) {
        toAmount = ""
        exchangeRate = nil
        
        if selectedFromCurrency?.id == currency.id {
            selectedFromCurrency = nil
        }
        
        if selectedFromCurrency != nil, !fromAmount.isEmpty {
            Task {
                await calculateRate()
            }
        }
    }

    func handleFromAmountChange(oldValue: String, newValue: String) {
        let filtered = newValue.filter { "0123456789.".contains($0) }
        if filtered != newValue {
            fromAmount = filtered
            return
        }

        if filtered.hasPrefix(".") {
            fromAmount = "0" + filtered
            return
        }

        let components = filtered.components(separatedBy: ".")
        if components.count > 2 {
            fromAmount = oldValue
            return
        }

        if let decimalPlaces = selectedFromCurrency?.decimal,
           let decimalIndex = filtered.firstIndex(of: ".") {
            let afterDecimal = filtered[filtered.index(after: decimalIndex)...]
            if afterDecimal.count > decimalPlaces {
                fromAmount = oldValue
                return
            }
        }

        if !newValue.isEmpty {
            Task {
                await calculateRate()
            }
        } else {
            toAmount = ""
        }
    }

    func setPercentage(_ percentage: Double) {
        guard let balanceString = selectedFromCurrency?.balance,
              let balance = Double(balanceString),
              balance > 0 else { return }

        let amount = balance * percentage
        let decimalPlaces = selectedFromCurrency?.decimal ?? 8

        let formattedAmount = String(format: "%.\(decimalPlaces)f", amount)
        fromAmount = trimTrailingZeros(formattedAmount)

        Task { await calculateRate() }
    }
    
    private func trimTrailingZeros(_ s: String) -> String {
        guard s.contains(".") else { return s }
        var out = s

        while out.last == "0" { out.removeLast() }

        if out.last == "." { out.removeLast() }

        if out.hasPrefix(".") { out = "0" + out }
        if out.hasPrefix("-.") { out = out.replacingOccurrences(of: "-.", with: "-0.") }

        return out
    }

    func configurePreselectedCurrencies(fromCode: String?, toCode: String?) {
        if let fromCode, let toCode, fromCode == toCode {
            pendingFromCode = "USD"
        } else {
            pendingFromCode = fromCode
        }
        pendingToCode = toCode
    }

    func setFeeOtherCurrency(_ value: Bool) {
        guard feeOtherCurrency != value else { return }
        feeOtherCurrency = value
        showUexcBanner = true
        Task {
            await calculateRate()
        }
    }

    var feeBannerState: FeeBannerState {
        if !feeOtherCurrency {
            return .savings
        }
        let items = feeDisplayItems
        let hasUexc = items.contains { $0.code == "UEXC" }
        let hasOther = items.contains { $0.code != "UEXC" }
        if hasUexc && hasOther {
            return .partialUexc
        }
        if hasUexc {
            return .none
        }
        return .needUexc
    }

    private func applyPendingSelections() {
        if let pendingFromCode,
           let fromCurrency = availableCurrencies.first(where: { $0.code == pendingFromCode }) {
            selectedFromCurrency = fromCurrency
        }
        if let pendingToCode,
           let toCurrency = availableCurrencies.first(where: { $0.code == pendingToCode }) {
            selectedToCurrency = toCurrency
        }
        pendingFromCode = nil
        pendingToCode = nil
    }

    private func isZeroAmount(_ value: String) -> Bool {
        let sanitized = value
            .replacingOccurrences(of: ",", with: "")
            .replacingOccurrences(of: " ", with: "")
        guard let decimal = Decimal(string: sanitized, locale: Locale(identifier: "en_US_POSIX")) else {
            return false
        }
        return decimal == 0
    }

    private func formatFeeAmount(code: String, amount: String) -> String {
        amount.formattedDecimal()
    }

    #if DEBUG
    func setExchangeRateForPreview(_ rate: ExchangeRateResponse) {
        exchangeRate = rate
    }
    #endif
    
    func calculateRate() async {
        guard let fromCurrency = selectedFromCurrency,
              let toCurrency = selectedToCurrency,
              !fromAmount.isEmpty,
              let amount = Double(fromAmount),
              amount > 0 else {
            exchangeRate = nil
            toAmount = ""
            return
        }
        
        isLoadingRate = true
        
        do {
            let request = ExchangeRateRequest(
                from: fromCurrency.id,
                to: toCurrency.id,
                amount: fromAmount,
                feeOtherCurrency: feeOtherCurrency
            )
            let response = try await api.getExchangeRate(request: request)
            exchangeRate = response.data
            toAmount = response.data.convert.formattedDecimal(precision: selectedToCurrency?.decimal ?? 8, usesGroupingSeparator: false)
            isLoadingRate = false
        } catch {
            ToastManager.shared.show(type: .error, message: "Failed to calculate exchange rate. Please try again.")
            exchangeRate = nil
            toAmount = ""
            isLoadingRate = false
        }
    }
    
    // MARK: - Navigation Methods
    func nextStep() {
        guard currentStep < maxSteps else { return }
        
        if currentStep == 1 {
            guard selectedFromCurrency != nil,
                  selectedToCurrency != nil,
                  !fromAmount.isEmpty,
                  exchangeRate != nil else {
                ToastManager.shared.show(type: .warning, message: "Please select currencies and enter amount")
                return
            }
            searchText = ""
        } else if currentStep == 2 {
            Task {
                await checkIf2faEnabled()
            }
            return
        }
        
        currentStep += 1
    }
    
    func previousStep() {
        guard currentStep > 1 else { return }
        currentStep -= 1
        searchText = ""
    }

    func prepareForConfirmFromBuyCrypto(fromCode: String, fromAmount: String, feeInUEXC: Bool) async {
        configurePreselectedCurrencies(fromCode: fromCode, toCode: "UEXC")
        self.fromAmount = fromAmount.trimmingCharacters(in: .whitespacesAndNewlines)
        feeOtherCurrency = feeInUEXC
        await loadCurrencies()
        await calculateRate()
        if selectedFromCurrency != nil, selectedToCurrency != nil, !self.fromAmount.isEmpty, exchangeRate != nil {
            currentStep = 2
        }
    }
    
    // MARK: - Exchange Methods
    
    func createExchange(oneTimePassword: String) {
        Task {
            await createExchange(oneTimePassword: oneTimePassword)
        }
    }
    
    private func checkIf2faEnabled() async {
        do {
            let response = try await api.getUser()
            
            if response.data.profile?.isTxn2faEnabled == true {
                showTwoFactorOverlay = true
            } else {
                await createExchange()
            }
        } catch { }
    }
    
    private func createExchange(oneTimePassword: String? = nil) async {
        guard let fromCurrency = selectedFromCurrency,
              let toCurrency = selectedToCurrency,
              !fromAmount.isEmpty else {
            ToastManager.shared.show(type: .error, message: "Please fill in all required fields")
            return
        }
        
        loadingState = .loading
        
        do {
            let request = CreateExchangeRequest(
                from: fromCurrency.id,
                to: toCurrency.id,
                amount: fromAmount,
                feeOtherCurrency: feeOtherCurrency,
                oneTimePassword: oneTimePassword
            )
            let response = try await api.createExchange(request: request)
            exchangeResult = response.data
            loadingState = .success
            currentStep += 1
            ToastManager.shared.show(type: .success, message: "Exchange completed successfully!")
        } catch {
            print("Exchange creation error: \(error)")
            if let decodingError = error as? DecodingError {
                print("Decoding error details: \(decodingError)")
                switch decodingError {
                case .keyNotFound(let key, let context):
                    print("Missing key: \(key.stringValue) at path: \(context.codingPath)")
                case .typeMismatch(let type, let context):
                    print("Type mismatch: expected \(type) at path: \(context.codingPath)")
                case .valueNotFound(let type, let context):
                    print("Value not found: \(type) at path: \(context.codingPath)")
                case .dataCorrupted(let context):
                    print("Data corrupted at path: \(context.codingPath), error: \(context.debugDescription)")
                @unknown default:
                    print("Unknown decoding error: \(decodingError)")
                }
            }
            let message = APIError.userFacingMessage(from: error)
            ToastManager.shared.show(type: .error, message: message)
            loadingState = .failure
        }
    }
    
    func swapCurrencies() {
        // Only swap if both currencies are selected
        guard let from = selectedFromCurrency,
              let to = selectedToCurrency else {
            return
        }
        
        // Don't swap if currencies are the same
        guard from.id != to.id else {
            return
        }
        
        // Store current values
        let tempFrom = from
        let tempTo = to
        let tempFromAmount = fromAmount
        let tempToAmount = toAmount
        
        exchangeRate = nil
        
        selectedFromCurrency = tempTo
        selectedToCurrency = tempFrom
        
        if !tempToAmount.isEmpty {
            fromAmount = tempToAmount
        } else {
            fromAmount = ""
        }
        
        toAmount = ""
        
        if !fromAmount.isEmpty {
            Task {
                await calculateRate()
            }
        }
    }
    
    /// Configure for Buy Crypto "Purchase Complete" screen (reuse of Exchange complete UI).
    func configureAsPurchaseComplete(youReceived: String, totalCharged: String) {
        currentStep = 3
        purchaseCompleteDisplay = PurchaseCompleteDisplay(youReceivedText: youReceived, totalChargedText: totalCharged)
    }

    func exchangeAgain() {
        currentStep = 1
        fromAmount = ""
        toAmount = ""
        exchangeRate = nil
        exchangeResult = nil
        purchaseCompleteDisplay = nil
        feeOtherCurrency = false
        hasSubmittedFeedback = false
        resetRating()
        
        if selectedFromCurrency == nil || selectedToCurrency == nil {
            if let usd = availableCurrencies.first(where: { $0.code == "USD" }) {
                selectedFromCurrency = usd
            }
            if let btc = availableCurrencies.first(where: { $0.code == "BTC" }) {
                selectedToCurrency = btc
            }
        }
    }

    // MARK: - PDF
    
    private var pdfTransactionId: Int? {
        exchangeResult?.transactionId ?? exchangeResult?.id ?? resolvedPdfTransactionId
    }
    
    var pdfWebURL: URL? {
        let baseWebUrl = EnvironmentConfig.webBaseURL
        if let rawUrl = exchangeResult?.pdfUrl?.trimmingCharacters(in: .whitespacesAndNewlines),
           !rawUrl.isEmpty {
            let sanitized = rawUrl.replacingOccurrences(of: " ", with: "%20")
            if let url = URL(string: sanitized), url.scheme != nil {
                return url
            }
            if sanitized.hasPrefix("/") {
                return URL(string: "\(baseWebUrl)\(sanitized)")
            }
            if !sanitized.contains("://") {
                return URL(string: "https://\(sanitized)")
            }
        }
        guard let id = pdfTransactionId else { return nil }
        return URL(string: "\(baseWebUrl)/v2/transactions/\(id)/pdf")
    }
    
    func openExchangePDF() {
        if let url = pdfWebURL {
            openPDF(url: url)
            return
        }
        
        Task {
            await resolveAndOpenExchangePDF()
        }
    }

    private func resolveAndOpenExchangePDF() async {
        if let latestId = await fetchLatestExchangeTransactionId() {
            resolvedPdfTransactionId = latestId
            if let url = pdfWebURL {
                openPDF(url: url)
                return
            }
        }
        
        ToastManager.shared.show(type: .error, message: "Unable to open PDF in browser. Transaction not found.")
    }
    
    private func fetchLatestExchangeTransactionId() async -> Int? {
        do {
            let response = try await api.getTransactions(
                page: 1,
                perPage: 20,
                dateFrom: nil,
                dateTo: nil,
                currency: nil,
                status: nil,
                type: nil,
                paymentMethod: nil
            )
            
            let transactions = response.data.data
            if let exchangeTransaction = transactions.first(where: {
                $0.transactionType.label.localizedCaseInsensitiveContains("exchange")
                || $0.paymentMethod.label.localizedCaseInsensitiveContains("exchange")
            }) {
                return exchangeTransaction.id
            }
            
            return transactions.first?.id
        } catch {
            ToastManager.shared.show(type: .error, message: "Unable to open PDF in browser. Failed to load transactions.")
            return nil
        }
    }
    
    private func openPDF(url: URL) {
        UIApplication.shared.open(url, options: [:]) { success in
            guard !success else { return }
            Task { @MainActor in
                ToastManager.shared.show(type: .error, message: "Unable to open PDF in browser.")
            }
        }
    }

    func handleStepChange() async {
        if currentStep == 3 {
            let alreadySubmitted = await checkFeedback(type: feedbackType)
            showRatingOverlay = !alreadySubmitted
        } else if currentStep == 1 {
            resetRating()
        }
    }

    func resetRating() {
        showRatingOverlay = false
        rating = 0
        ratingNote = ""
    }

    // MARK: - Feedback
    
    func checkFeedback(type: Int) async -> Bool {
        guard !hasSubmittedFeedback else { return true }
        do {
            let response = try await api.checkFeedback(type: type)
            hasSubmittedFeedback = response.data.result
            return response.data.result
        } catch {
            return false
        }
    }
    
    func submitFeedback(rating: Int, type: Int, description: String?) async -> Bool {
        do {
            let request = FeedbackRequest(rating: rating, type: type, description: description)
            _ = try await api.addFeedback(request: request)
            hasSubmittedFeedback = true
            ToastManager.shared.show(type: .success, message: "Thank you for your feedback!")
            return true
        } catch {
            ToastManager.shared.show(type: .error, message: "Failed to submit feedback. Please try again.")
            return false
        }
    }
}
