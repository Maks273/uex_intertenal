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
    @Published var errorMessage: String?
    @Published private(set) var isSubmitting: Bool = false
    
    @Published private(set) var availableCurrencies: [CurrencyDetail] = []
    @Published private(set) var availablePaymentMethods: [WithdrawalSettingItem] = []
    
    let api: APIManagerProtocol
    private var cancellables = Set<AnyCancellable>()
    
    init(api: APIManagerProtocol) {
        self.api = api
        setupBindings()
    }
    
    var selectedCurrencyCode: String {
        selectedCurrency?.code ?? "USD"
    }
    
    var availableBalanceText: String {
        "500 \(selectedCurrencyCode)"
    }
    
    var feeText: String {
        let fee = limitInfo?.totalFee ?? "0"
        return "\(selectedCurrencyCode) \(fee.formattedDecimal())"
    }
    
    var totalText: String {
        let amount = amountText.isEmpty ? "0" : amountText
        return "\(selectedCurrencyCode) \(amount)"
    }
    
    var uexcLogoUrl: URL? {
        let uexc = availableCurrencies.first { $0.code.uppercased() == "UEXC" }
        return uexc?.logoUrl
    }
    
    func loadData() async {
        guard loadingState != .loading else { return }
        loadingState = .loading
        
        do {
            let response = try await api.getWithdrawalSettings()
            availablePaymentMethods = response.data.map { mapSetting($0) }
            if selectedPaymentMethod == nil {
                selectedPaymentMethod = availablePaymentMethods.first
            }
            loadingState = .success
        } catch {
            errorMessage = "Failed to load payment methods."
            loadingState = .failure
        }
    }
    
    func setMaxAmount() {
        amountText = "500"
    }
    
    func submitWithdrawal() async -> Bool {
        guard let currency = selectedCurrency, let paymentMethod = selectedPaymentMethod else { return false }
        guard !amountText.isEmpty else { return false }
        
        isSubmitting = true
        defer { isSubmitting = false }
        
        do {
            let request = CreateFiatWithdrawalRequest(
                currencyId: currency.id,
                withdrawalsSettingId: paymentMethod.id,
                amount: amountText,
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
        guard !amountText.isEmpty else { return }
        
        do {
            let response = try await api.checkFiatWithdrawalLimit(
                CheckFiatWithdrawalLimitRequest(
                    currencyId: currency.id,
                    withdrawalsSettingId: paymentMethod.id,
                    amount: amountText,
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
            img: setting.paymentMethodData.img,
            email: setting.paymentMethodData.data?.email,
            phone: setting.paymentMethodData.data?.phone
        )
    }
}

