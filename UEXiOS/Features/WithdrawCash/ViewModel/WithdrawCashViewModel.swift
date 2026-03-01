//
//  WithdrawCashViewModel.swift
//  UEXiOS
//
//  Created by Maks Paidych on 23.01.2026.
//

import Foundation
import Combine

enum FeePaymentOption: CaseIterable, Identifiable {
    case uexc
    case fiat
    
    var id: String {
        switch self {
        case .uexc:
            return "uexc"
        case .fiat:
            return "fiat"
        }
    }
    
    func title(fiatCode: String? = nil) -> String {
        switch self {
        case .fiat:
            return fiatCode?.uppercased() ?? "USD"
        case .uexc:
            return "UEXC"
        }
    }
}

struct FeeDisplay {
    let code: String
    let formattedAmount: String
}

enum WithdrawActionContext {
    case selectCurrency
    case reviewOrder
}

@MainActor class WithdrawCashViewModel: ObservableObject {
    @Published var selectedPaymentMethod: WithdrawalSettingItem?
    @Published var selectedCurrency: CurrencyDetail?
    @Published var amountText: String = ""
    @Published var selectedFeePayment: FeePaymentOption = .fiat
    @Published private(set) var loadingState: LoadingState = .idle
    /// From POST /api/withdrawal/fiat/check-limit: charge_percentage_fee (%), fix_percentage_fee (fixed), total_fee, min_limit, max_limit, fee_other_currency[]. Used for fee display, min/max validation, and limit banner.
    @Published private(set) var limitInfo: FiatWithdrawalLimitResponse?
    @Published private(set) var withdrawalLimitsDay: WithdrawalLimitsDayResponse?
    @Published private(set) var withdrawalLimits: WithdrawalLimitsResponse?
    @Published private(set) var availableFiatPaymentMethods: [WithdrawalPaymentMethodResponse] = []
    @Published private(set) var availableCountries: [CountryResponse] = []
    @Published private(set) var isSubmitting: Bool = false
    
    @Published private(set) var balances: [Balance] = []
    @Published private(set) var cachedCurrencies: [CurrencyDetail] = []
    @Published private(set) var availableCurrencies: [CurrencyDetail] = []
    @Published private(set) var availablePaymentMethods: [WithdrawalSettingItem] = []
    @Published private(set) var didSubmitWithdrawal: Bool = false
    @Published var paymentMethodSearchText: String = ""
    @Published var currencySearchText: String = ""

    /// Email where the 6-character verification code is sent (for confirm screen copy).
    let verificationEmail: String?
    /// Six single-character strings for the verification code input (digits and letters, e.g. DED30C).
    @Published var verificationCodes: [String] = Array(repeating: "", count: 6)
    @Published var verificationFirstResponders: [Bool] = [true, false, false, false, false, false]
    @Published var resendCooldownRemaining: Int = 0
    @Published private(set) var isSendingEmailCode: Bool = false
    private let resendCooldownSeconds = 60
    /// Cooldown end time so the timer stays correct when the app returns from background.
    private var resendCooldownEndDate: Date?
    private var resendCooldownTimer: Timer?

    /// 6-digit code from Google Authenticator; set in 2FA step before calling submitWithdrawal.
    var oneTimePasswordForWithdrawal: String = ""
    
    let api: APIManagerProtocol
    private let balancesRepository: BalancesRepository
    private var cancellables = Set<AnyCancellable>()
    
    // Track previous selections to avoid resetting on initial setup.
    private var lastSelectedCurrencyId: Int?
    private var lastSelectedPaymentMethodId: Int?
    private var needsPaymentMethodsRefreshOnAppear: Bool = false
    /// When opening from wallet detail, pass the wallet's currency code to preselect after currencies load.
    private var pendingPreselectedCurrencyCode: String?
    
    init(api: APIManagerProtocol, userEmail: String? = nil, preselectedCurrencyCode: String? = nil) {
        self.api = api
        self.balancesRepository = BalancesRepository(api: api)
        self.verificationEmail = userEmail
        self.pendingPreselectedCurrencyCode = preselectedCurrencyCode
        setupBindings()
    }

    var verificationCode: String {
        verificationCodes.joined()
    }

    func setVerificationCode(at index: Int, value: String) {
        guard index >= 0, index < verificationCodes.count else { return }
        verificationCodes[index] = value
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

    func changeVerificationFirstResponder(_ index: Int) {
        guard index >= 0, index < verificationFirstResponders.count else { return }
        verificationFirstResponders = verificationFirstResponders.indices.map { $0 == index }
    }

    func hideVerificationKeyboard() {
        verificationFirstResponders = Array(repeating: false, count: verificationFirstResponders.count)
    }

    func requestEmailCode() async {
        guard resendCooldownRemaining == 0 else { return }
        guard selectedPaymentMethod != nil else {
            ToastManager.shared.show(type: .error, message: "Please select a payment method.")
            return
        }
        isSendingEmailCode = true
        defer { isSendingEmailCode = false }
        do {
            _ = try await api.sendWithdrawalEmailCode()
            startResendCooldown()
        } catch {
            ToastManager.shared.show(type: .error, message: "Failed to send verification code.")
        }
    }

    private func startResendCooldown() {
        resendCooldownTimer?.invalidate()
        resendCooldownEndDate = Date().addingTimeInterval(TimeInterval(resendCooldownSeconds))
        resendCooldownRemaining = resendCooldownSeconds
        let timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            self?.tickResendCooldown()
        }
        resendCooldownTimer = timer
        RunLoop.main.add(timer, forMode: .common)
    }

    /// Call when the confirm view appears so the countdown is correct after returning from background.
    func refreshResendCooldownIfNeeded() {
        tickResendCooldown()
    }

    private func tickResendCooldown() {
        guard let end = resendCooldownEndDate else { return }
        let remaining = max(0, Int(end.timeIntervalSince(Date())))
        resendCooldownRemaining = remaining
        if remaining == 0 {
            resendCooldownTimer?.invalidate()
            resendCooldownTimer = nil
            resendCooldownEndDate = nil
        }
    }
    
    var selectedCurrencyCode: String {
        selectedCurrency?.code ?? "USD"
    }

    var fiatCurrencies: [CurrencyDetail] {
        fiatCurrencies(from: availableCurrencies)
    }
    
    var availableBalanceText: String {
        let amount = availableBalanceValue
        return "\(formatAmount(amount)) \(selectedCurrencyCode)"
    }

    private var availableBalanceValue: String {
        if let selectedId = selectedCurrency?.id,
           let balance = balances.first(where: { $0.currency.id == selectedId })?.balance {
            return balance
        }
        if let balance = balances.first(where: { $0.currency.code.uppercased() == selectedCurrencyCode.uppercased() })?.balance {
            return balance
        }
        return withdrawalLimitsDay?.residue ?? "0"
    }
    
    /// Fee options: always show both UEXC and withdrawal currency so user can switch (API may return only one option depending on current selection).
    var feeOptions: [FeeOptionItem] {
        guard limitInfo != nil else {
            return [
                FeeOptionItem(id: FeePaymentOption.uexc.id, title: FeePaymentOption.uexc.title(), isSelected: selectedFeePayment == .uexc, onSelect: { [weak self] in self?.selectedFeePayment = .uexc }),
                FeeOptionItem(id: FeePaymentOption.fiat.id, title: FeePaymentOption.fiat.title(fiatCode: selectedCurrencyCode), isSelected: selectedFeePayment == .fiat, onSelect: { [weak self] in self?.selectedFeePayment = .fiat })
            ]
        }
        // Always show both options so selecting UEXC does not hide the option to pay in withdrawal currency.
        return [
            FeeOptionItem(id: FeePaymentOption.uexc.id, title: FeePaymentOption.uexc.title(), isSelected: selectedFeePayment == .uexc, onSelect: { [weak self] in self?.selectedFeePayment = .uexc }),
            FeeOptionItem(id: FeePaymentOption.fiat.id, title: FeePaymentOption.fiat.title(fiatCode: selectedCurrencyCode), isSelected: selectedFeePayment == .fiat, onSelect: { [weak self] in self?.selectedFeePayment = .fiat })
        ]
    }

    /// Min withdrawal amount from check-limit API (min_limit). For validation and optional UI hint.
    var minLimitText: String? {
        guard let min = limitInfo?.minLimit, !min.isEmpty else { return nil }
        return formatAmount(min)
    }

    /// Max withdrawal amount from check-limit API (max_limit). For validation and optional UI hint.
    var maxLimitText: String? {
        guard let max = limitInfo?.maxLimit, !max.isEmpty else { return nil }
        return formatAmount(max)
    }

    var feeDisplayItems: [FeeDisplay] {
        (limitInfo?.feeOtherCurrency ?? []).map { item in
            FeeDisplay(
                code: item.code,
                formattedAmount: item.amount.formattedDecimal()
            )
        }
    }

    /// Total fee in the selected payment currency (UEXC or withdrawal currency). Must match the selected fee option.
    /// When paying in withdrawal currency (USD): prefer feeOtherCurrency amount, else totalFee from API, else compute from chargePercentageFee (and fixPercentageFee if present).
    var totalFeeText: String {
        if selectedFeePayment == .uexc {
            var fee: String = ""
            if let list = limitInfo?.feeOtherCurrency,
               let item = list.first(where: { $0.code.uppercased() == "UEXC" }),
               !item.amount.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                fee = "\(item.code) \(item.amount.formattedDecimal())"
            }
            if let totalFee = limitInfo?.totalFee, !totalFee.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                fee += " \(selectedCurrencyCode) \(totalFee.formattedDecimal())"
            }
            return fee
        }
        if let list = limitInfo?.feeOtherCurrency, let item = list.first(where: { $0.code.uppercased() != "UEXC" }), !item.amount.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return "\(item.code) \(item.amount.formattedDecimal())"
        }
        if let totalFee = limitInfo?.totalFee, !totalFee.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return "\(selectedCurrencyCode) \(totalFee.formattedDecimal())"
        }
        guard let feeAmount = computedFiatFeeDecimal else { return "-" }
        let formatted = NSDecimalNumber(decimal: feeAmount).stringValue
        return "\(selectedCurrencyCode) \(formatAmount(formatted))"
    }

    /// Fee payment chips are clickable whenever we have limit info (user chose method, currency and amount).
    var isFeeOptionsEnabled: Bool {
        limitInfo != nil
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

    var feeText: String {
        if selectedFeePayment == .uexc {
            if let list = limitInfo?.feeOtherCurrency,
               let item = list.first(where: { $0.code.uppercased() == "UEXC" }),
               !item.amount.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                return "\(item.code) \(item.amount.formattedDecimal())"
            }
            if let totalFee = limitInfo?.totalFee, !totalFee.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                return "UEXC \(totalFee.formattedDecimal())"
            }
            return "UEXC -"
        }
        if let list = limitInfo?.feeOtherCurrency, let item = list.first(where: { $0.code.uppercased() != "UEXC" }), !item.amount.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return "\(item.code) \(item.amount.formattedDecimal())"
        }
        guard let feeAmount = computedFiatFeeDecimal else { return "-" }
        let formatted = NSDecimalNumber(decimal: feeAmount).stringValue
        return "\(selectedCurrencyCode) \(formatAmount(formatted))"
    }
    
    var withdrawAmountText: String {
        let amount = amountText.isEmpty ? "0" : amountText
        return "\(selectedCurrencyCode) \(formatAmount(amount))"
    }
    
    var totalText: String {
        let amount = apiAmountDecimal ?? 0
        // When fee is paid in UEXC, total is only the withdrawal amount (in withdrawal currency); fee is in another currency and shown separately.
        let total: Decimal
        if selectedFeePayment == .uexc {
            total = amount
        } else {
            let fee = feeDecimal ?? 0
            total = amount + fee
        }
        let formatted = NSDecimalNumber(decimal: total).stringValue
        return "\(selectedCurrencyCode) \(formatAmount(formatted))"
    }
    
    var uexcLogoUrl: URL? {
        if let uexc = availableCurrencies.first(where: { $0.code.uppercased() == "UEXC" }) {
            return uexc.logoUrl
        }
        if let uexcBalance = balances.first(where: { $0.currency.code.uppercased() == "UEXC" }) {
            return uexcBalance.currency.logoUrl
        }
        if let uexcCached = cachedCurrencies.first(where: { $0.code.uppercased() == "UEXC" }) {
            return uexcCached.logoUrl
        }
        return nil
    }

    var shouldShowFeeBanner: Bool {
        selectedFeePayment == .fiat
    }

    var isLimitExceeded: Bool {
        limitExceedState()?.isExceeded ?? false
    }

    var limitBannerText: String? {
        guard let state = limitExceedState(), state.isExceeded else { return nil }
        let residueDisplay = state.residueText
        return "Your daily withdrawal limit is \(state.limitText) \(selectedCurrencyCode), with \(residueDisplay) \(selectedCurrencyCode) remaining today. Complete the verification process to upgrade your tier."
    }

    var isBalanceInsufficient: Bool {
        guard let amount = apiAmountDecimal, amount > 0 else { return false }
        let balanceValue = parseDecimal(availableBalanceValue) ?? 0
        return amount > balanceValue
    }

    var isAmountValid: Bool {
        guard let amount = apiAmountDecimal else { return false }
        return amount > 0
    }

    /// True when user chose to pay fee in UEXC but their UEXC balance is less than the fee amount.
    var isUexcFeeInsufficient: Bool {
        guard selectedFeePayment == .uexc else { return false }
        guard let feeRequired = feeDecimal, feeRequired > 0 else { return false }
        let uexcBalanceStr = balances.first(where: { $0.currency.code.uppercased() == "UEXC" })?.balance
        let uexcBalance = parseDecimal(uexcBalanceStr) ?? 0
        return uexcBalance < feeRequired
    }

    var isReviewOrderDisabled: Bool {
        isLimitExceeded || isBalanceInsufficient || isUexcFeeInsufficient
    }

    func paymentMethodAlertMessage(for context: WithdrawActionContext) -> String? {
        guard selectedPaymentMethod == nil else { return nil }
        switch context {
        case .selectCurrency:
            return "Please choose a payment method first."
        case .reviewOrder:
            return "Please choose a payment method before continuing."
        }
    }

    var amountAlertMessage: String? {
        isAmountValid ? nil : "Please enter an amount before continuing."
    }

    var paymentMethodContactRows: [(title: String, value: String)] {
        var rows: [(title: String, value: String)] = []
        if let phone = selectedPaymentMethod?.phone, !phone.isEmpty {
            rows.append((title: "Mobile Number", value: phone))
        }
        if let email = selectedPaymentMethod?.email, !email.isEmpty {
            rows.append((title: "Email", value: email))
        }
        if let zelleId = selectedPaymentMethod?.zelleId, !zelleId.isEmpty {
            rows.append((title: "Zelle ID", value: zelleId))
        }
        if rows.isEmpty {
            rows.append((title: "Contact Info", value: "-"))
        }
        return rows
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

    func filteredPaymentMethods(searchText: String) -> [WithdrawalSettingItem] {
        guard !searchText.isEmpty else { return availablePaymentMethods }
        return availablePaymentMethods.filter {
            $0.label.localizedCaseInsensitiveContains(searchText) ||
            ($0.email?.localizedCaseInsensitiveContains(searchText) ?? false) ||
            ($0.phone?.localizedCaseInsensitiveContains(searchText) ?? false) ||
            ($0.zelleId?.localizedCaseInsensitiveContains(searchText) ?? false) ||
            ($0.wiseTag?.localizedCaseInsensitiveContains(searchText) ?? false) ||
            ($0.accountName?.localizedCaseInsensitiveContains(searchText) ?? false) ||
            ($0.bankName?.localizedCaseInsensitiveContains(searchText) ?? false)
        }
    }

    var paymentMethodsEmptyTitleText: String {
        loadingState == .loading ? "Loading..." : "No payment methods available"
    }

    var paymentMethodsEmptySubTitleText: String {
        loadingState == .loading
        ? "Please wait while we load your payment methods."
        : "Add a payment method to continue with your transaction."
    }
    
    func loadData() async {
        guard loadingState != .loading else { return }
        loadingState = .loading
        
        async let balancesTask = balancesRepository.loadEnrichedBalances()
        async let settingsTask = api.getWithdrawalSettings()
        async let paymentMethodsTask = api.getFiatWithdrawalPaymentMethods()
        async let countriesTask = api.getCountries()
        
        let settingsResponse = try? await settingsTask
        if let settingsResponse {
            availablePaymentMethods = settingsResponse.data.map { mapSetting($0) }
            loadingState = .success
        } else {
            ToastManager.shared.show(type: .error, message: "Failed to load payment methods.")
            loadingState = .failure
        }
        
        availableFiatPaymentMethods = (try? await paymentMethodsTask)?.data ?? []
        availableCountries = (try? await countriesTask)?.data ?? []
        withdrawalLimitsDay = (try? await api.getWithdrawalLimitsDay())?.data
        withdrawalLimits = (try? await api.getWithdrawalLimits())?.data
        balances = await balancesTask ?? []
        cachedCurrencies = await balancesRepository.cacheManager.getCachedCurrencies() ?? []
        applyPaymentMethodLogosIfNeeded()
        if pendingPreselectedCurrencyCode != nil {
            await ensureCurrenciesLoaded()
        }
    }
    
    func setMaxAmount() {
        amountText = formatAmount(availableBalanceValue)
    }
    
    func submitWithdrawal() async -> Bool {
        guard let currency = selectedCurrency, let paymentMethod = selectedPaymentMethod else {
            ToastManager.shared.show(type: .error, message: "Please select a payment method.")
            return false
        }
        
        guard let amount = apiAmountString else {
            ToastManager.shared.show(type: .error, message: "Please enter a valid amount.")
            return false
        }
        
        guard let amountDecimal = apiAmountDecimal, amountDecimal > 0 else {
            ToastManager.shared.show(type: .error, message: "Amount must be greater than 0.")
            return false
        }
        
        let balanceValue = parseDecimal(availableBalanceValue) ?? 0
        if amountDecimal > balanceValue {
            ToastManager.shared.show(type: .error, message: "Insufficient balance.")
            return false
        }
        
        if let minLimit = parseDecimal(limitInfo?.minLimit), amountDecimal < minLimit {
            let formattedMin = formatAmount(minLimit.description)
            ToastManager.shared.show(type: .error, message: "Minimum withdrawal amount is \(formattedMin) \(selectedCurrencyCode).")
            return false
        }
        
        if let maxLimit = parseDecimal(limitInfo?.maxLimit), amountDecimal > maxLimit {
            let formattedMax = formatAmount(maxLimit.description)
            ToastManager.shared.show(type: .error, message: "Maximum withdrawal amount is \(formattedMax) \(selectedCurrencyCode).")
            return false
        }

        guard verificationCode.count == 6 else {
            ToastManager.shared.show(type: .error, message: "Please enter the 6-character verification code.")
            return false
        }

        guard oneTimePasswordForWithdrawal.count == 6 else {
            ToastManager.shared.show(type: .error, message: "Please enter the 6-digit code from Google Authenticator.")
            return false
        }
        
        isSubmitting = true
        defer { isSubmitting = false }
        
        do {
            let emailCode = verificationCode
            let request = CreateFiatWithdrawalRequest(
                currencyId: currency.id,
                withdrawalsSettingId: paymentMethod.id,
                amount: amount,
                oneTimePassword: oneTimePasswordForWithdrawal,
                code: emailCode,
                feeOtherCurrency: selectedFeePayment == .uexc
            )
            
            print("Creating withdrawal with request: \(request)")
            
            _ = try await api.createFiatWithdrawal(request)
            ToastManager.shared.show(type: .success, message: "Withdrawal request submitted successfully!")
            return true
        } catch {
            let message: String
            if let apiError = error as? APIError {
                message = apiError.errorMessage
            } else {
                message = "Failed to create withdrawal: \(error.localizedDescription)"
            }
            ToastManager.shared.show(type: .error, message: message)
            return false
        }
    }

    func confirmWithdrawal() async {
        let success = await submitWithdrawal()
        if success {
            didSubmitWithdrawal = true
        }
    }

    func resetSubmissionState() {
        didSubmitWithdrawal = false
        oneTimePasswordForWithdrawal = ""
    }

    func setOneTimePasswordForWithdrawal(_ code: String) {
        oneTimePasswordForWithdrawal = code
    }

    func resetForNewWithdrawal() {
        selectedPaymentMethod = nil
        selectedCurrency = nil
        amountText = ""
        selectedFeePayment = .fiat
        limitInfo = nil
        paymentMethodSearchText = ""
        currencySearchText = ""
    }

    func handleMissingPaymentMethod(for context: WithdrawActionContext) {
        if let message = paymentMethodAlertMessage(for: context) {
            ToastManager.shared.show(type: .warning, message: message)
        }
    }

    func handleMissingAmount() {
        let message = amountAlertMessage ?? "Please enter an amount before continuing."
        ToastManager.shared.show(type: .warning, message: message)
    }

    /// Ensures withdrawal payment methods are loaded when opening selection screens.
    /// This is intentionally lightweight (no forced reload) to avoid extra requests.
    func ensurePaymentMethodsLoaded() async {
        guard availablePaymentMethods.isEmpty else { return }
        await loadData()
    }

    func markPaymentMethodsNeedsRefreshOnAppear() {
        needsPaymentMethodsRefreshOnAppear = true
    }

    func refreshPaymentMethodsIfNeededOnAppear() async {
        guard needsPaymentMethodsRefreshOnAppear else { return }
        needsPaymentMethodsRefreshOnAppear = false
        await refreshPaymentMethods()
    }

    /// Refreshes withdrawal settings list (used after adding/editing methods in Withdrawal Settings flow).
    /// Does not touch global `loadingState` to avoid UI flicker in the main withdraw flow.
    func refreshPaymentMethods() async {
        do {
            let settingsResponse = try await api.getWithdrawalSettings()
            availablePaymentMethods = settingsResponse.data.map { mapSetting($0) }
            applyPaymentMethodLogosIfNeeded()
        } catch {
            ToastManager.shared.show(type: .error, message: "Failed to refresh payment methods.")
        }
    }

    func ensureCurrenciesLoaded() async {
        // Allow currency selection even without payment method.
        if let method = selectedPaymentMethod {
            guard availableCurrencies.isEmpty else { return }
            await loadAllowedCurrencies(for: method)
            return
        }
        
        guard availableCurrencies.isEmpty else { return }
        
        if !cachedCurrencies.isEmpty {
            availableCurrencies = fiatCurrencies(from: cachedCurrencies)
            applyPreselectedCurrencyIfNeeded()
            return
        }
        
        do {
            let response = try await AsyncRetryHelper.withRetryOnce { try await api.getCurrencies() }
            availableCurrencies = fiatCurrencies(from: response.data)
            applyPreselectedCurrencyIfNeeded()
        } catch {
            ToastManager.shared.show(type: .error, message: APIError.userFacingMessage(from: error))
        }
    }

    private func applyPreselectedCurrencyIfNeeded() {
        if let code = pendingPreselectedCurrencyCode {
            pendingPreselectedCurrencyCode = nil
            if let match = availableCurrencies.first(where: { $0.code.uppercased() == code.uppercased() }) {
                selectedCurrency = match
                return
            }
        }
        if selectedCurrency == nil {
            selectedCurrency = availableCurrencies.first
        }
    }
    
    private func setupBindings() {
        $selectedPaymentMethod
            .removeDuplicates(by: { $0?.id == $1?.id })
            .sink { [weak self] method in
                guard let self else { return }
                self.handleSelectedPaymentMethodChange(method)
                guard let method else { return }
                Task { await self.loadAllowedCurrencies(for: method) }
            }
            .store(in: &cancellables)

        $selectedCurrency
            .removeDuplicates(by: { $0?.id == $1?.id })
            .sink { [weak self] currency in
                self?.handleSelectedCurrencyChange(currency)
            }
            .store(in: &cancellables)
        
        Publishers.CombineLatest3($selectedCurrency, $amountText, $selectedFeePayment)
            .debounce(for: .milliseconds(350), scheduler: RunLoop.main)
            .sink { [weak self] _, _, _ in
                guard let self else { return }
                Task { await self.checkLimit() }
            }
            .store(in: &cancellables)
    }

    private func handleSelectedPaymentMethodChange(_ method: WithdrawalSettingItem?) {
        defer { lastSelectedPaymentMethodId = method?.id }
        guard let newId = method?.id else { return }
        guard let lastId = lastSelectedPaymentMethodId, lastId != newId else { return }
        
        // Payment method change invalidates amount/limit state.
        // Keep the selected currency if it is still allowed for the chosen method.
        amountText = ""
        selectedFeePayment = .fiat
        limitInfo = nil
    }

    private func handleSelectedCurrencyChange(_ currency: CurrencyDetail?) {
        defer { lastSelectedCurrencyId = currency?.id }
        guard let newId = currency?.id else { return }
        guard let lastId = lastSelectedCurrencyId, lastId != newId else { return }
        
        // Currency change should reset amount + limit/fee state.
        amountText = ""
        selectedFeePayment = .fiat
        limitInfo = nil
    }
    
    private func loadAllowedCurrencies(for method: WithdrawalSettingItem) async {
        do {
            let response = try await AsyncRetryHelper.withRetryOnce {
                try await api.getAllowedWithdrawalCurrencies(
                    AllowWithdrawalCurrenciesRequest(paymentMethodId: method.paymentMethodId)
                )
            }
            let filtered = fiatCurrencies(from: response.data)
            availableCurrencies = filtered
            if let selected = selectedCurrency,
               let match = availableCurrencies.first(where: { $0.id == selected.id }) {
                selectedCurrency = match
            } else {
                applyPreselectedCurrencyIfNeeded()
            }
        } catch {
            ToastManager.shared.show(type: .error, message: APIError.userFacingMessage(from: error))
        }
    }
    
    private func checkLimit() async {
        guard let currency = selectedCurrency, let paymentMethod = selectedPaymentMethod else { return }
        guard let amount = apiAmountString else { return }
        
        do {
            let response = try await api.checkFiatWithdrawalLimit(
                CheckFiatWithdrawalLimitRequest(
                    currencyId: currency.id,
                    withdrawalsSettingId: paymentMethod.id,
                    amount: amount,
                    feeOtherCurrency: selectedFeePayment == .uexc
                )
            )
            limitInfo = response.data
        } catch {
            limitInfo = nil
        }
    }
    
    private func mapSetting(_ setting: WithdrawalSettingResponse) -> WithdrawalSettingItem {
        WithdrawalSettingItem(id: setting.id,
                              paymentMethodId: setting.paymentMethodData.paymentMethodId,
                              label: setting.paymentMethodData.label,
                              img: setting.paymentMethodData.img ?? paymentMethodLogo(for: setting.paymentMethodData.paymentMethodId)!,
                              email: setting.paymentMethodData.data?.email,
                              phone: setting.paymentMethodData.data?.phone,
                              zelleId: setting.paymentMethodData.data?.zelleId,
                              wiseTag: setting.paymentMethodData.data?.wiseTag,
                              accountName: setting.paymentMethodData.data?.accountName,
                              accountNumber: setting.paymentMethodData.data?.accountNumber,
                              bankName: setting.paymentMethodData.data?.bankName,
                              branchName: setting.paymentMethodData.data?.bankBranchName,
                              branchCity: setting.paymentMethodData.data?.bankBranchCity,
                              billingAddress: setting.paymentMethodData.data?.bankBranchAddress,
                              swiftCode: setting.paymentMethodData.data?.swiftCode,
                              country: setting.paymentMethodData.data?.country
        )
    }

    private func applyPaymentMethodLogosIfNeeded() {
        guard !availableFiatPaymentMethods.isEmpty else { return }
        availablePaymentMethods = availablePaymentMethods.map { item in
            guard item.img == nil else { return item }
            return WithdrawalSettingItem(
                id: item.id,
                paymentMethodId: item.paymentMethodId,
                label: item.label,
                img: paymentMethodLogo(for: item.paymentMethodId)!,
                email: item.email,
                phone: item.phone,
                zelleId: item.zelleId,
                wiseTag: item.wiseTag,
                accountName: item.accountName,
                accountNumber: item.accountNumber,
                bankName: item.bankName,
                branchName: item.branchName,
                branchCity: item.branchCity,
                billingAddress: item.billingAddress,
                swiftCode: item.swiftCode,
                country: item.country
            )
        }
        if let selected = selectedPaymentMethod,
           let updated = availablePaymentMethods.first(where: { $0.id == selected.id }) {
            selectedPaymentMethod = updated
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

    private func paymentMethodLogo(for paymentMethodId: Int) -> String? {
        availableFiatPaymentMethods.first(where: { $0.id == paymentMethodId })?.img
    }

    private func fiatCurrencies(from currencies: [CurrencyDetail]) -> [CurrencyDetail] {
        currencies.filter { currency in
            if let type = currency.type?.lowercased() {
                return type == "fiat"
            }
            if let chainShortName = currency.chain?.shortName.lowercased() {
                return chainShortName == "fiat"
            }
            return false
        }
    }
    
    private func formatAmount(_ amount: String) -> String {
        return amount.formattedDecimalCompact(usesGroupingSeparator: true)
    }

    private func currencyPrecision(for code: String) -> Int? {
        if let selectedCurrency {
            return selectedCurrency.decimal
        }
        if let balancePrecision = balances.first(where: { $0.currency.code.uppercased() == code.uppercased() })?.currency.decimal {
            return balancePrecision
        }
        return cachedCurrencies.first(where: { $0.code.uppercased() == code.uppercased() })?.decimal
    }

    private func parseDecimal(_ value: String?) -> Decimal? {
        guard let value, !value.isEmpty else { return nil }
        return Decimal(
            string: value.replacingOccurrences(of: ",", with: ""),
            locale: Locale(identifier: "en_US_POSIX")
        )
    }

    /// When paying in fiat (USD): fee from feeOtherCurrency, else totalFee, else amount * (chargePercentageFee/100) + fixPercentageFee.
    private var computedFiatFeeDecimal: Decimal? {
        if let list = limitInfo?.feeOtherCurrency, let item = list.first(where: { $0.code.uppercased() != "UEXC" }) {
            return parseDecimal(item.amount)
        }
        if let totalFee = limitInfo?.totalFee, !totalFee.isEmpty, let fee = parseDecimal(totalFee) {
            return fee
        }
        guard let amount = apiAmountDecimal, amount > 0 else { return nil }
        let pct = parseDecimal(limitInfo?.chargePercentageFee) ?? 0
        let fixed = parseDecimal(limitInfo?.fixPercentageFee) ?? 0
        let percentagePart = amount * pct / 100
        return percentagePart + fixed
    }

    private var feeDecimal: Decimal? {
        if selectedFeePayment == .uexc {
            if let list = limitInfo?.feeOtherCurrency, let item = list.first(where: { $0.code.uppercased() == "UEXC" }) {
                return parseDecimal(item.amount)
            }
            return parseDecimal(limitInfo?.totalFee)
        }
        return computedFiatFeeDecimal
    }

    /// Int64.max often used by backend for "unlimited" remaining; avoid showing raw number in UI.
    private static let residueUnlimitedThreshold = Decimal(string: "9223372036854775807")!

    private func limitExceedState() -> (isExceeded: Bool, limitText: String, residueText: String)? {
        guard let amount = apiAmountDecimal else { return nil }

        let residueString = withdrawalLimitsDay?.residue ?? "0"
        let residueValue = parseDecimal(residueString) ?? 0

        let tierLimitString = withdrawalLimits?.tier1 ?? withdrawalLimits?.tier0 ?? withdrawalLimits?.tier2
        let maxLimitString = limitInfo?.maxLimit

        let tierLimitValue = parseDecimal(tierLimitString)
        let maxLimitValue = parseDecimal(maxLimitString)

        let isTierUnlimited = tierLimitString?.lowercased() == "unlimited"
        let exceedsResidue = residueValue > 0 && residueValue < Self.residueUnlimitedThreshold && amount > residueValue
        let exceedsTier = !isTierUnlimited && (tierLimitValue ?? 0) > 0 && amount > (tierLimitValue ?? 0)
        let exceedsMax = (maxLimitValue ?? 0) > 0 && amount > (maxLimitValue ?? 0)

        let limitTextSource = tierLimitString ?? maxLimitString ?? "0"
        let limitText = limitTextSource.formattedDecimal()
        let residueText: String
        if residueValue >= Self.residueUnlimitedThreshold {
            residueText = "unlimited"
        } else {
            residueText = residueString.formattedDecimal()
        }

        return (exceedsResidue || exceedsTier || exceedsMax, limitText, residueText)
    }

    private var apiAmountDecimal: Decimal? {
        guard let amount = apiAmountString else { return nil }
        return Decimal(string: amount, locale: Locale(identifier: "en_US_POSIX"))
    }

    private var apiAmountString: String? {
        let sanitized = amountText
            .replacingOccurrences(of: ",", with: "")
            .replacingOccurrences(of: " ", with: "")
        guard let decimal = Decimal(string: sanitized, locale: Locale(identifier: "en_US_POSIX")),
              let currency = selectedCurrency else {
            return nil
        }
        
        return formatAmountForAPI(NSDecimalNumber(decimal: decimal).stringValue, currency: currency)
    }
    
    private func formatAmountForAPI(_ amount: String, currency: CurrencyDetail) -> String {
        guard let decimal = Decimal(string: amount, locale: Locale(identifier: "en_US_POSIX")) else {
            return amount
        }
        
        let formatter = NumberFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 0
        formatter.maximumFractionDigits = currency.decimal
        formatter.usesGroupingSeparator = false
        
        return formatter.string(from: NSDecimalNumber(decimal: decimal)) ?? amount
    }
}
