//
//  SendCryptoViewModel.swift
//  UEXiOS
//
//  Created by Maks Paidych on 22.01.2026.
//

import Foundation
import Combine
import UIKit


struct SendCryptoAddress: Identifiable, Hashable {
    let id = UUID()
    let address: String
    let network: String
}

@MainActor class SendCryptoViewModel: ObservableObject, LoadableViewModel {
    @Published private(set) var currentStep: Int = 1
    @Published var searchText: String = ""
    @Published private(set) var availableCryptos: [Balance] = []
    @Published private(set) var availableNetworks: [Balance] = []
    @Published var selectedCrypto: Balance?
    @Published var selectedNetwork: Balance?
    @Published private(set) var loadingState: LoadingState = .idle
    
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
    
    @Published var recipientText: String = ""
    @Published var amountText: String = ""
    @Published var destinationTagText: String = ""
    @Published var savedAddresses: [SendCryptoAddress] = []
    @Published var selectedAddress: SendCryptoAddress?

    @Published private(set) var availableBalance: Decimal?
    @Published private(set) var checkLimitResult: CheckCryptoWithdrawalLimitData?
    /// Min limit parsed from 422 error (e.g. "The amount is less than the minimum limit 1.00000000") so we can show it when amount is invalid.
    @Published private(set) var lastMinLimitFromError: String?
    @Published private(set) var isCheckingLimit: Bool = false
    @Published private(set) var isCreating: Bool = false
    @Published var selectedFeeCurrencyId: Int?

    /// 6-character verification code from email (for POST create: "code").
    @Published var verificationCodes: [String] = Array(repeating: "", count: 6)
    /// 6-digit code from Google Authenticator (for POST create: "one_time_password").
    var oneTimePasswordForWithdrawal: String = ""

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
    /// When set, present ReceiptPDFView (fullScreenCover). Cleared on dismiss.
    @Published var receiptItem: ReceiptPDFItem?

    let api: APIManagerProtocol
    private let balancesRepository: BalancesRepository
    private var allBalances: [Balance] = []
    private var cancellables = Set<AnyCancellable>()
    
    /// Number of router pops from Complete screen to reach the start of Send Crypto flow.
    let sendCryptoFlowPopCountToStart: Int
    
    init(api: APIManagerProtocol, preselectedBalance: Balance? = nil) {
        self.sendCryptoFlowPopCountToStart = preselectedBalance != nil ? 3 : 4
        self.api = api
        self.balancesRepository = BalancesRepository(api: api)
        
        $selectedCrypto
            .removeDuplicates(by: { $0?.id == $1?.id })
            .sink { [weak self] crypto in
                guard let self else { return }
                guard crypto != nil else { return }
                self.selectedNetwork = nil
                self.searchText = ""
                self.currentStep = 2
            }
            .store(in: &cancellables)
        
        $selectedNetwork
            .removeDuplicates(by: { $0?.id == $1?.id })
            .sink { [weak self] network in
                guard let self else { return }
                guard network != nil else { return }
                self.searchText = ""
                self.currentStep = 3
            }
            .store(in: &cancellables)
        $selectedAddress
            .removeDuplicates(by: { $0?.id == $1?.id })
            .sink { [weak self] address in
                guard let self else { return }
                guard let address else { return }
                self.recipientText = address.address
            }
            .store(in: &cancellables)

        if let balance = preselectedBalance {
            selectedCrypto = balance
        }
    }

    var verificationCode: String {
        verificationCodes.joined()
    }

    func setVerificationCodes(_ newCodes: [String]) {
        let digits = Array(newCodes.prefix(verificationCodes.count))
        for (i, value) in digits.enumerated() {
            verificationCodes[i] = value
        }
        for i in digits.count..<verificationCodes.count {
            verificationCodes[i] = ""
        }
    }

    /// Sends email verification code for crypto withdrawal. Call when user opens the email verification step.
    func requestEmailCode() async {
        do {
            _ = try await api.sendWithdrawalEmailCode()
        } catch {
            errorMessage = "Failed to send verification code to your email."
        }
    }

    func setOneTimePasswordForWithdrawal(_ code: String) {
        oneTimePasswordForWithdrawal = code
    }

    /// Use in Previews to show fee payment and balance without calling API.
    convenience init(
        api: APIManagerProtocol,
        preselectedBalance: Balance? = nil,
        previewCheckLimit: CheckCryptoWithdrawalLimitData? = nil,
        previewAvailableBalance: Decimal? = nil
    ) {
        self.init(api: api, preselectedBalance: preselectedBalance)
        checkLimitResult = previewCheckLimit
        availableBalance = previewAvailableBalance
        if let first = previewCheckLimit?.feeOtherCurrency?.first {
            selectedFeeCurrencyId = first.id
        } else if previewCheckLimit != nil {
            selectedFeeCurrencyId = -1
        }
    }

    var filteredCryptos: [Balance] {
        if searchText.isEmpty {
            return availableCryptos
        }
        return availableCryptos.filter { balance in
            balance.currency.code.localizedCaseInsensitiveContains(searchText) ||
            balance.currency.name.localizedCaseInsensitiveContains(searchText)
        }
    }
    
    var filteredNetworks: [Balance] {
        guard let selectedCrypto = selectedCrypto else { return [] }
        let networksForCrypto = availableNetworks.filter { balance in
            balance.currency.code == selectedCrypto.currency.code
        }
        
        if searchText.isEmpty {
            return networksForCrypto
        }
        return networksForCrypto.filter { balance in
            balance.currency.code.localizedCaseInsensitiveContains(searchText) ||
            balance.currency.name.localizedCaseInsensitiveContains(searchText)
        }
    }
    
    var filteredAddresses: [SendCryptoAddress] {
        if searchText.isEmpty {
            return savedAddresses
        }
        return savedAddresses.filter { address in
            address.address.localizedCaseInsensitiveContains(searchText) ||
            address.network.localizedCaseInsensitiveContains(searchText)
        }
    }
    
    var selectedNetworkDisplayName: String {
        guard let selectedNetwork = selectedNetwork else { return "" }
        let title = selectedNetwork.currency.chainTitle ?? selectedNetwork.currency.network
        let code = selectedNetwork.currency.chainShortName ?? selectedNetwork.currency.network
        if title.isEmpty {
            return selectedNetwork.currency.code
        }
        return "\(title) (\(code))"
    }
    
    var selectedCurrencyCode: String {
        if let selectedNetwork = selectedNetwork {
            return selectedNetwork.currency.code
        }
        return selectedCrypto?.currency.code ?? ""
    }

    var selectedCurrencyId: Int? {
        selectedNetwork?.currency.id
    }

    /// When true, destination_tag field must be shown and required.
    var hasDestinationTag: Bool {
        selectedNetwork?.currency.hasDestinationTag == true
    }

    var accountNameText: String {
        "UEX.US"
    }

    /// Available balance from API for "Account UEX.US" row (e.g. "9.22337203 USDT").
    var availableBalanceText: String {
        guard let balance = availableBalance, balance >= 0 else { return "—" }
        let formatted = NSDecimalNumber(decimal: balance).stringValue
        guard !selectedCurrencyCode.isEmpty else { return formatted }
        return "\(formatted) \(selectedCurrencyCode)"
    }

    /// Synthetic IDs when API returns empty fee_other_currency (same pattern as Exchange: UEXC + crypto).
    private static let feeOptionIdCrypto = -1
    private static let feeOptionIdUexc = -2

    /// Fee options: from API when available; otherwise UEXC + selected crypto (like Confirm Exchange).
    var feeOptions: [FeeOptionItem] {
//        let data = checkLimitResult
//        let other = data?.feeOtherCurrency ?? []
//        if !other.isEmpty {
//            return other.map { item in
//                FeeOptionItem(
//                    id: "\(item.id)",
//                    title: item.code,
//                    isSelected: currentSelected == item.id,
//                    onSelect: { [weak self] in
//                        self?.selectedFeeCurrencyId = item.id
//                    }
//                )
//            }
//        }
//        // When API returns no fee_other_currency, show UEXC + crypto like Exchange.
        guard !selectedCurrencyCode.isEmpty else { return [] }
        let currentSelected = selectedFeeCurrencyId
        let uexcItem = FeeOptionItem(
            id: "\(Self.feeOptionIdUexc)",
            title: "UEXC",
            isSelected: currentSelected == Self.feeOptionIdUexc,
            onSelect: { [weak self] in
                self?.selectedFeeCurrencyId = Self.feeOptionIdUexc
            }
        )
        let cryptoItem = FeeOptionItem(
            id: "\(Self.feeOptionIdCrypto)",
            title: selectedCurrencyCode,
            isSelected: currentSelected == Self.feeOptionIdCrypto || currentSelected == nil,
            onSelect: { [weak self] in
                self?.selectedFeeCurrencyId = Self.feeOptionIdCrypto
            }
        )
        return [uexcItem, cryptoItem]
    }

    var totalFeeText: String {
        guard !isCheckingLimit else { return "Loading" }
        guard let data = checkLimitResult else { return "N/A" }
        if selectedFeeCurrencyId == Self.feeOptionIdUexc {
            var fee: String = ""
            if let list = data.feeOtherCurrency,
               let item = list.first(where: { $0.code.uppercased() == "UEXC" }),
               !item.amount.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                fee = "\(item.code) \(item.amount.formattedDecimal())"
            }
            if let totalFee = data.totalFee, !totalFee.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, let totalFeeDouble = Double(totalFee), totalFeeDouble > 0 {
                fee += " \(selectedCurrencyCode) \(totalFee.formattedDecimal())"
            }
            return fee
        }
//        if selectedFeeCurrencyId == Self.feeOptionIdUexc {
//            return "UEXC 0"
//        }
        let amount = (data.totalFee ?? "0").trimmingCharacters(in: .whitespacesAndNewlines)
        return amount.isEmpty ? "\(selectedCurrencyCode) 0" : "\(selectedCurrencyCode) \(amount.formattedDecimal())"
    }

    var isFeeOptionsEnabled: Bool {
        !amountText.isEmpty
    }

    /// Selected fee option's currency code (e.g. "UEXC", "USDT") for banner logic.
    private var selectedFeeCurrencyCode: String? {
        guard let id = selectedFeeCurrencyId else { return nil }
        if id == Self.feeOptionIdUexc { return "UEXC" }
        if id == Self.feeOptionIdCrypto { return selectedCurrencyCode.isEmpty ? nil : selectedCurrencyCode }
        return checkLimitResult?.feeOtherCurrency?.first(where: { $0.id == id })?.code
    }

    var feeBannerState: FeeBannerState {
        guard let code = selectedFeeCurrencyCode else { return .none }
        if code.uppercased() != "UEXC" {
            return .savings
        }
        let items = checkLimitResult?.feeOtherCurrency ?? []
        if items.isEmpty {
            return .needUexc
        }
        let hasUexc = items.contains { $0.code.uppercased() == "UEXC" }
        let hasOther = items.contains { $0.code.uppercased() != "UEXC" }
        if hasUexc && hasOther { return .partialUexc }
        return .needUexc
    }

    var uexcLogoUrl: URL? {
        allBalances.first { $0.currency.code.uppercased() == "UEXC" }?.currency.logoUrl
    }

    /// Use as task id to debounce check-limit when amount/recipient/destinationTag/fee choice change.
    var checkLimitInputId: String {
        "\(amountText)-\(recipientText)-\(destinationTagText)-\(selectedFeeCurrencyId ?? 0)"
    }

    func invalidateCheckLimit() {
        checkLimitResult = nil
        lastMinLimitFromError = nil
    }

    /// Clears form fields when user leaves the form screen (pops back). Not called when pushing to Confirm.
    func resetFormFields() {
        amountText = ""
        recipientText = ""
        destinationTagText = ""
        invalidateCheckLimit()
    }

    /// Set to true before navigating to Confirm so we don't clear fields when form view disappears.
    var didPushToConfirm: Bool = false

    /// Display: "USDT 500" (currency then amount).
    var transferAmountText: String {
        let formattedAmount = amountText.formattedDecimal()
        guard !formattedAmount.isEmpty, !selectedCurrencyCode.isEmpty else { return "" }
        return "\(selectedCurrencyCode) \(formattedAmount)"
    }

    /// Display: "USDT 500" (currency then amount).
    var totalAmountText: String {
        guard !isCheckingLimit else { return "Loading" }
        if let gross = checkLimitResult?.grossAmount, !gross.isEmpty {
            return "\(selectedCurrencyCode) \(gross.formattedDecimal(precision: 8))"
        }
        return "N/A"
    }

    /// Min limit from check-limit metadata or from 422 error (parsed decimal).
    var minLimitDecimal: Decimal? {
        let s = checkLimitResult?.metadata?.minLimit ?? lastMinLimitFromError
        guard let s = s, !s.isEmpty,
              let d = Decimal(string: s, locale: Locale(identifier: "en_US_POSIX")) else { return nil }
        return d
    }

    /// Max limit from API (metadata.max_limit). Nil when not yet loaded or max_limit is null.
    private var maxLimitFromApiDecimal: Decimal? {
        guard let maxStr = checkLimitResult?.metadata?.maxLimit, !maxStr.isEmpty,
              let d = Decimal(string: maxStr, locale: Locale(identifier: "en_US_POSIX")) else { return nil }
        return d
    }

    /// For display: show API max_limit when present, otherwise available balance (when max_limit is null).
    var effectiveMaxLimitDecimal: Decimal? {
        let available = availableBalance ?? 0
        if let apiMax = maxLimitFromApiDecimal {
            return apiMax
        }
        return available > 0 ? available : nil
    }

    /// For validation and setMaxAmount: cap by available balance.
    private var effectiveMaxCappedByBalance: Decimal? {
        let available = availableBalance ?? 0
        guard available > 0 else { return nil }
        if let apiMax = maxLimitFromApiDecimal {
            return min(available, apiMax)
        }
        return available
    }

    /// Raw min limit from API metadata or from 422 error message so user sees min even when amount is invalid. Includes currency code when from error (e.g. "1.00000000 SOL").
    var minLimitText: String? {
        guard availableBalance != nil else { return "N/A" }
        if let s = checkLimitResult?.metadata?.minLimit, !s.isEmpty { return s.formattedDecimal(precision: 2, style: .trimZeros) }
        if let s = lastMinLimitFromError, !s.isEmpty {
            return selectedCurrencyCode.isEmpty ? s : "\(s) \(selectedCurrencyCode)"
        }
        return "N/A"
    }

    /// Raw max limit from API metadata for display. When API returns null, show available balance (e.g. "212.9 USDT").
    var maxLimitText: String? {
        guard let balance = availableBalance else { return "N/A" }
        if let max = checkLimitResult?.metadata?.maxLimit, !max.isEmpty { return max }
        return NSDecimalNumber(decimal: balance).stringValue
    }

    /// True when we have enough input to call check-limit (amount > 0, recipient, optional destination tag). Used to fetch limits even when amount is below min so we can show "Min X" under the field.
    var hasAmountAndRecipientForCheckLimit: Bool {
        let sanitized = amountText
            .replacingOccurrences(of: ",", with: ".")
            .replacingOccurrences(of: " ", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        let amount = Decimal(string: sanitized, locale: Locale(identifier: "en_US_POSIX")) ?? 0
        let hasRecipient = !recipientText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        let destinationTagOk = !hasDestinationTag || !destinationTagText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        return amount > 0 && hasRecipient && destinationTagOk
    }

    var isReviewEnabled: Bool {
        return checkLimitResult != nil
        let sanitized = amountText
            .replacingOccurrences(of: ",", with: "")
            .replacingOccurrences(of: " ", with: "")
        let amount = Decimal(string: sanitized, locale: Locale(identifier: "en_US_POSIX")) ?? 0
        let hasRecipient = !recipientText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        let destinationTagOk = !hasDestinationTag || !destinationTagText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        guard amount > 0 && hasRecipient && destinationTagOk else { return false }
        if let minLimit = minLimitDecimal, amount < minLimit { return false }
        if let maxLimit = effectiveMaxCappedByBalance, amount > maxLimit { return false }
        return true
    }

    /// True when current amount is below the minimum limit (so we can highlight "Min X" in the form).
    var isAmountBelowMin: Bool {
        let sanitized = amountText
            .replacingOccurrences(of: ",", with: ".")
            .replacingOccurrences(of: " ", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        guard let amount = Decimal(string: sanitized, locale: Locale(identifier: "en_US_POSIX")), amount > 0 else { return false }
        guard let minLimit = minLimitDecimal else { return false }
        return amount < minLimit
    }

    func loadData() async {
        guard loadingState != .loading else { return }
        loadingState = .loading
        
        do {
            if let balances = await balancesRepository.loadEnrichedBalances() {
                allBalances = balances
                availableCryptos = uniqueCryptos(from: balances)
                availableNetworks = balances.filter { !isMetal($0) && $0.currency.type != "fiat" }
                loadingState = .success
                return
            }
            
            loadingState = .failure
            ToastManager.shared.show(type: .error, message: "Failed to load cryptocurrencies. Please try again.")
        } catch is CancellationError {
            loadingState = .idle
            return
        } catch let urlError as URLError where urlError.code == .cancelled {
            loadingState = .idle
            return
        } catch let apiError as APIError where apiError.statusCode == 401 {
            loadingState = .idle
            return
        } catch {
            loadingState = .failure
            ToastManager.shared.show(type: .error, message: "Failed to load cryptocurrencies. Please try again.")
        }
    }
    
    func selectCrypto(_ crypto: Balance) {
        selectedCrypto = crypto
    }
    
    func selectNetwork(_ network: Balance) {
        selectedNetwork = network
    }
    
    func selectAddress(_ address: SendCryptoAddress) {
        selectedAddress = address
    }
    
    func setMaxAmount() {
        if let effectiveMax = effectiveMaxCappedByBalance, effectiveMax > 0 {
            amountText = NSDecimalNumber(decimal: effectiveMax).stringValue
            return
        }
        if let available = availableBalance, available > 0 {
            amountText = NSDecimalNumber(decimal: available).stringValue
            return
        }
        let balance = selectedNetwork?.balance ?? selectedCrypto?.balance ?? ""
        amountText = balance.formattedDecimal()
    }

    func loadAvailableBalance() async {
        guard let currencyId = selectedCurrencyId else {
            availableBalance = nil
            return
        }
        do {
            let response = try await api.getCryptoAvailableBalance(currencyId: currencyId)
            availableBalance = response.data?.amount
        } catch {
            availableBalance = nil
        }
    }

    /// true = pay fee in UEXC, false = pay fee in withdrawal currency . Used for check-limit and create request.
    private var payFeeInUEXC: Bool {
        selectedFeeCurrencyId == Self.feeOptionIdUexc
    }

    /// Fetches check-limit with amount "0" to get metadata (min_limit, max_limit). Not used on form load: API returns 422 (amount must be > 0, recipient required, currency_id must be allowed). Min/max come from loadCheckLimit() once user has entered amount and recipient.
    func loadCheckLimitForLimitsOnly() async {
        guard let currencyId = selectedCurrencyId else { return }
        let recipient = recipientText.trimmingCharacters(in: .whitespacesAndNewlines)

        do {
            let request = CheckCryptoWithdrawalLimitRequest(
                currencyId: currencyId,
                amount: "0",
                recipient: recipient.isEmpty ? "" : recipient,
                destinationTag: {
                    let tag = hasDestinationTag ? destinationTagText.trimmingCharacters(in: .whitespacesAndNewlines) : ""
                    return tag.isEmpty ? nil : tag
                }(),
                feeOtherCurrency: payFeeInUEXC
            )
            let response = try await api.checkCryptoWithdrawalLimit(request)
            if response.status == true, let data = response.data {
                checkLimitResult = data
                if selectedFeeCurrencyId == nil {
                    if let first = data.feeOtherCurrency?.first {
                        selectedFeeCurrencyId = first.id
                    } else {
                        selectedFeeCurrencyId = Self.feeOptionIdCrypto
                    }
                }
            }
        } catch {
            // Don't show error for limits-only fetch; user will get limits when they enter amount
        }
    }

    /// Call before navigating to confirm screen. Returns true if check succeeded.
    func loadCheckLimit() async -> Bool {
        guard let currencyId = selectedCurrencyId else { return false }
        let recipient = recipientText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !recipient.isEmpty else { return false }
        let amount = amountText.replacingOccurrences(of: ",", with: ".").trimmingCharacters(in: .whitespacesAndNewlines)
        guard !amount.isEmpty else { return false }

        isCheckingLimit = true
        checkLimitResult = nil
        defer { isCheckingLimit = false }

        do {
            let request = CheckCryptoWithdrawalLimitRequest(
                currencyId: currencyId,
                amount: amount,
                recipient: recipient,
                destinationTag: {
                    let tag = hasDestinationTag ? destinationTagText.trimmingCharacters(in: .whitespacesAndNewlines) : ""
                    return tag.isEmpty ? nil : tag
                }(),
                feeOtherCurrency: payFeeInUEXC
            )
            let response = try await api.checkCryptoWithdrawalLimit(request)
            if response.status == true, let data = response.data {
                checkLimitResult = data
                lastMinLimitFromError = nil
                if selectedFeeCurrencyId == nil {
                    if let first = data.feeOtherCurrency?.first {
                        selectedFeeCurrencyId = first.id
                    } else {
                        selectedFeeCurrencyId = Self.feeOptionIdCrypto
                    }
                }
                return true
            }
            return false
        } catch let apiError as APIError {
            if case .badResponse(422, let data) = apiError, let data = data {
                lastMinLimitFromError = Self.parseMinLimitFromErrorResponse(data)
            } else {
                lastMinLimitFromError = nil
            }
            errorMessage = APIError.userFacingMessage(from: apiError)
            return false
        } catch {
            lastMinLimitFromError = nil
            errorMessage = error.localizedDescription
            return false
        }
    }

    /// Extracts min limit from 422 body e.g. errors.amount or message = "The amount is less than the minimum limit 1.00000000."
    private static func parseMinLimitFromErrorResponse(_ data: Data) -> String? {
        guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else { return nil }
        let errors = json["errors"] as? [String: Any]
        let amountMessage = (errors?["amount"] as? String) ?? (errors?["amount"] as? [String])?.first ?? ""
        let topMessage = json["message"] as? String ?? ""
        let textsToSearch = [amountMessage, topMessage].filter { !$0.isEmpty }
        // Match "minimum limit 1.00000000" or "min 1" or "at least 1.0" etc.
        let patterns = [
            "minimum limit ([0-9]+(?:\\.[0-9]*)?)",
            "min(?:imum)?\\s+(?:limit\\s+)?([0-9]+(?:\\.[0-9]*)?)",
            "at least ([0-9]+(?:\\.[0-9]*)?)",
            "Required: ([0-9]+(?:\\.[0-9]*)?)"
        ]
        for text in textsToSearch {
            for pattern in patterns {
                if let regex = try? NSRegularExpression(pattern: pattern, options: .caseInsensitive),
                   let match = regex.firstMatch(in: text, range: NSRange(text.startIndex..., in: text)),
                   let range = Range(match.range(at: 1), in: text) {
                    return String(text[range])
                }
            }
        }
        return nil
    }

    /// Create withdrawal. Call from confirm screen. Returns true on success.
    func createWithdrawal(oneTimePassword: String? = nil, code: String? = nil) async -> Bool {
        guard let currencyId = selectedCurrencyId else { return false }
        let recipient = recipientText.trimmingCharacters(in: .whitespacesAndNewlines)
        let amount = amountText.replacingOccurrences(of: ",", with: ".").trimmingCharacters(in: .whitespacesAndNewlines)
        guard !recipient.isEmpty, !amount.isEmpty else { return false }

        isCreating = true
        defer { isCreating = false }

        do {
            let request = CreateCryptoWithdrawalRequest(
                currencyId: currencyId,
                amount: amount,
                recipient: recipient,
                destinationTag: {
                    let tag = hasDestinationTag ? destinationTagText.trimmingCharacters(in: .whitespacesAndNewlines) : ""
                    return tag.isEmpty ? nil : tag
                }(),
                feeOtherCurrency: payFeeInUEXC,
                oneTimePassword: oneTimePassword,
                code: code
            )
            let response = try await api.createCryptoWithdrawal(request)
            if response.status == true {
                currentStep = 5
                return true
            }
            errorMessage = "Withdrawal failed."
            return false
        } catch let apiError as APIError {
            errorMessage = APIError.userFacingMessage(from: apiError)
            return false
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    func confirmTransfer() {
        currentStep = 5
        ToastManager.shared.show(type: .success, message: "Money has been transferred successfully")
    }
    
    func load() async {
        await loadData()
    }
    
    /// Returns generated receipt PDF URL for presenting receipt screen; nil on failure.
    func receiptPDFURL() -> URL? {
        let code = selectedCurrencyCode
        let amountPart = totalAmountText.split(separator: " ", maxSplits: 1).dropFirst().joined().trimmingCharacters(in: .whitespaces)
        let total = amountPart.isEmpty || totalAmountText == "N/A" ? "—" : String(amountPart)
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        let tx = TxModel(
            uuid: "SEND-\(Int(Date().timeIntervalSince1970))",
            createdAt: formatter.string(from: Date()),
            currencyCode: code.isEmpty ? "—" : code,
            status: "success",
            total: total
        )
        var metadata: [(title: String, value: String)] = [
            ("Type", "Crypto Transfer"),
        ]
        if !recipientText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            metadata.append(("Recipient", recipientText.trimmingCharacters(in: .whitespacesAndNewlines)))
        }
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

    func openTransferPDF() {
        // View presents receipt screen using openReceipt() / receiptPDFURL().
    }

    func copyRecipientAddress() {
        let trimmed = recipientText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        UIPasteboard.general.string = trimmed
        ToastManager.shared.show(type: .success, message: "Address copied to clipboard")
    }
    
    private func isMetal(_ balance: Balance) -> Bool {
        let type = (balance.currency.type ?? "").lowercased()
        if type == "metal" || type == "commodities" { return true }
        if (balance.currency.chainShortName ?? "").uppercased() == "METAL" { return true }
        return false
    }

    private func uniqueCryptos(from balances: [Balance]) -> [Balance] {
        let nonFiatBalances = balances.filter { !isMetal($0) && $0.currency.type != "fiat" }
        let nonUexCoins = nonFiatBalances.filter { $0.currency.code.lowercased() != "uexc" && $0.currency.code.lowercased() != "$uex" }
        let baseBalances = nonUexCoins.filter { $0.currency.isBase == true }
        let sourceBalances = baseBalances.isEmpty ? nonFiatBalances : baseBalances
        var seenCurrencyIds = Set<Int>()
        var uniqueCryptos: [Balance] = []
        
        for balance in sourceBalances {
            if !seenCurrencyIds.contains(balance.currency.id) {
                seenCurrencyIds.insert(balance.currency.id)
                uniqueCryptos.append(balance)
            }
        }
        
        return uniqueCryptos
    }
}
