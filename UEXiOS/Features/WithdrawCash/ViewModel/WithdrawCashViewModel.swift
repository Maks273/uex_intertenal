//
//  WithdrawCashViewModel.swift
//  UEXiOS
//
//  Created by Maks Paidych on 23.01.2026.
//

import Foundation
import Combine

enum FeePaymentOption: String, CaseIterable, Identifiable {
    case uexc = "UEXC"
    case usd = "USD"
    
    var id: String { rawValue }
}

@MainActor class WithdrawCashViewModel: ObservableObject {
    @Published var selectedPaymentMethod: WithdrawalSettingItem?
    @Published var selectedCurrency: CurrencyDetail?
    @Published var amountText: String = ""
    @Published var selectedFeePayment: FeePaymentOption = .usd
    @Published private(set) var loadingState: LoadingState = .idle
    @Published private(set) var limitInfo: FiatWithdrawalLimitResponse?
    @Published private(set) var withdrawalLimitsDay: WithdrawalLimitsDayResponse?
    @Published private(set) var withdrawalLimits: WithdrawalLimitsResponse?
    @Published private(set) var availableFiatPaymentMethods: [WithdrawalPaymentMethodResponse] = []
    @Published private(set) var availableCountries: [CountryResponse] = []
    @Published var errorMessage: String?
    @Published private(set) var isSubmitting: Bool = false
    
    @Published private(set) var balances: [Balance] = []
    @Published private(set) var cachedCurrencies: [CurrencyDetail] = []
    @Published private(set) var availableCurrencies: [CurrencyDetail] = []
    @Published private(set) var availablePaymentMethods: [WithdrawalSettingItem] = []
    
    let api: APIManagerProtocol
    private let balancesRepository: BalancesRepository
    private var cancellables = Set<AnyCancellable>()
    
    init(api: APIManagerProtocol) {
        self.api = api
        self.balancesRepository = BalancesRepository(api: api)
        setupBindings()
    }
    
    var selectedCurrencyCode: String {
        selectedCurrency?.code ?? "USD"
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
    
    var feeText: String {
        guard let feeValue = limitInfo?.chargePercentageFee, !feeValue.isEmpty else {
            return "-"
        }
        let sanitized = feeValue.replacingOccurrences(of: ",", with: "")
        let decimal = Decimal(string: sanitized, locale: Locale(identifier: "en_US_POSIX")) ?? 0
        guard decimal != 0 else { return "-" }
        return "\(selectedCurrencyCode) \(feeValue.formattedDecimal())"
    }
    
    var withdrawAmountText: String {
        let amount = amountText.isEmpty ? "0" : amountText
        return "\(selectedCurrencyCode) \(amount)"
    }
    
    var totalText: String {
        let amount = apiAmountDecimal ?? 0
        let fee = feeDecimal ?? 0
        let total = amount + fee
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
        selectedFeePayment == .usd
    }

    var isLimitExceeded: Bool {
        limitExceedState()?.isExceeded ?? false
    }

    var limitBannerText: String? {
        guard let state = limitExceedState(), state.isExceeded else { return nil }
        return "Your daily withdrawal limit is \(state.limitText) \(selectedCurrencyCode), with \(state.residueText) \(selectedCurrencyCode) remaining today. Complete the verification process to upgrade your tier."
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
            errorMessage = "Failed to load payment methods."
            loadingState = .failure
        }
        
        availableFiatPaymentMethods = (try? await paymentMethodsTask)?.data ?? []
        availableCountries = (try? await countriesTask)?.data ?? []
        withdrawalLimitsDay = (try? await api.getWithdrawalLimitsDay())?.data
        withdrawalLimits = (try? await api.getWithdrawalLimits())?.data
        balances = await balancesTask ?? []
        cachedCurrencies = await balancesRepository.cacheManager.getCachedCurrencies() ?? []
        applyPaymentMethodLogosIfNeeded()
    }
    
    func setMaxAmount() {
        amountText = formatAmount(availableBalanceValue)
    }
    
    func submitWithdrawal() async -> Bool {
        guard let currency = selectedCurrency, let paymentMethod = selectedPaymentMethod else { return false }
        guard let amount = apiAmountString else { return false }
        
        isSubmitting = true
        defer { isSubmitting = false }
        
        do {
            let request = CreateFiatWithdrawalRequest(
                currencyId: currency.id,
                withdrawalsSettingId: paymentMethod.id,
                amount: amount,
                oneTimePassword: "999999",
                feeOtherCurrency: selectedFeePayment == .uexc
            )
            _ = try await api.createFiatWithdrawal(request)
            return true
        } catch {
            errorMessage = "Failed to create withdrawal."
            return false
        }
    }

    func ensureCurrenciesLoaded() async {
        guard availableCurrencies.isEmpty, let method = selectedPaymentMethod else { return }
        await loadAllowedCurrencies(for: method)
    }
    
    private func setupBindings() {
        $selectedPaymentMethod
            .removeDuplicates(by: { $0?.id == $1?.id })
            .sink { [weak self] method in
                guard let self, let method else { return }
                Task { await self.loadAllowedCurrencies(for: method) }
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
    
    private func loadAllowedCurrencies(for method: WithdrawalSettingItem) async {
        do {
            let response = try await api.getAllowedWithdrawalCurrencies(
                AllowWithdrawalCurrenciesRequest(paymentMethodId: method.paymentMethodId)
            )
            availableCurrencies = response.data
            if selectedCurrency == nil {
                selectedCurrency = availableCurrencies.first
            }
        } catch {
            errorMessage = "Failed to load currencies."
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
        WithdrawalSettingItem(
            id: setting.id,
            paymentMethodId: setting.paymentMethodData.paymentMethodId,
            label: setting.paymentMethodData.label,
            img: setting.paymentMethodData.img ?? paymentMethodLogo(for: setting.paymentMethodData.paymentMethodId),
            email: setting.paymentMethodData.data?.email,
            phone: setting.paymentMethodData.data?.phone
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
                img: paymentMethodLogo(for: item.paymentMethodId),
                email: item.email,
                phone: item.phone
            )
        }
        if let selected = selectedPaymentMethod,
           let updated = availablePaymentMethods.first(where: { $0.id == selected.id }) {
            selectedPaymentMethod = updated
        }
    }

    private func paymentMethodLogo(for paymentMethodId: Int) -> String? {
        availableFiatPaymentMethods.first(where: { $0.id == paymentMethodId })?.img
    }
    
    private func formatAmount(_ amount: String) -> String {
        let precision = currencyPrecision(for: selectedCurrencyCode) ?? 2
        return amount.formattedDecimal(precision: precision, usesGroupingSeparator: true)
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

    private var feeDecimal: Decimal? {
        guard let feeValue = limitInfo?.chargePercentageFee, !feeValue.isEmpty else { return nil }
        return parseDecimal(feeValue)
    }

    private func limitExceedState() -> (isExceeded: Bool, limitText: String, residueText: String)? {
        guard let amount = apiAmountDecimal else { return nil }

        let residueString = withdrawalLimitsDay?.residue ?? "0"
        let residueValue = parseDecimal(residueString) ?? 0

        let tierLimitString = withdrawalLimits?.tier1 ?? withdrawalLimits?.tier0 ?? withdrawalLimits?.tier2
        let maxLimitString = limitInfo?.maxLimit

        let tierLimitValue = parseDecimal(tierLimitString)
        let maxLimitValue = parseDecimal(maxLimitString)

        let isTierUnlimited = tierLimitString?.lowercased() == "unlimited"
        let exceedsResidue = residueValue > 0 && amount > residueValue
        let exceedsTier = !isTierUnlimited && (tierLimitValue ?? 0) > 0 && amount > (tierLimitValue ?? 0)
        let exceedsMax = (maxLimitValue ?? 0) > 0 && amount > (maxLimitValue ?? 0)

        let limitTextSource = tierLimitString ?? maxLimitString ?? "0"
        let limitText = limitTextSource.formattedDecimal()
        let residueText = residueString.formattedDecimal()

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
        guard let decimal = Decimal(string: sanitized, locale: Locale(identifier: "en_US_POSIX")) else {
            return nil
        }
        return NSDecimalNumber(decimal: decimal).stringValue
    }
}

