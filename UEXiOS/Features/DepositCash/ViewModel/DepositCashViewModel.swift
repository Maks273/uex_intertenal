//
//  DepositCashViewModel.swift
//  UEXiOS
//
//  Created by Maks Paidych on 23.01.2026.
//

import Combine

@MainActor class DepositCashViewModel: ObservableObject {
    @Published var selectedPaymentMethod: CashPaymentMethod?
    @Published var selectedCurrency: CurrencyOption?
    @Published var amountText: String = ""
    @Published var selectedFeePayment: FeePaymentOption = .usd
    
    @Published var availableCurrencies: [CurrencyOption] = [
        CurrencyOption(code: "USD", name: "US Dollar"),
        CurrencyOption(code: "EUR", name: "Euro"),
        CurrencyOption(code: "GBP", name: "British Pound"),
        CurrencyOption(code: "CAD", name: "Canadian Dollar"),
        CurrencyOption(code: "AUD", name: "Australian Dollar")
    ]
    
    @Published var availablePaymentMethods: [CashPaymentMethod] = [
        CashPaymentMethod(type: .card, title: "VISA / MASTERCARD"),
        CashPaymentMethod(type: .paypal, title: "PAYPAL"),
        CashPaymentMethod(type: .zelle, title: "ZELLE"),
        CashPaymentMethod(type: .wire, title: "WIRE TRANSFER")
    ]

    let api: APIManagerProtocol

    init(api: APIManagerProtocol) {
        self.api = api
    }

    var selectedCurrencyCode: String {
        selectedCurrency?.code ?? "USD"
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
}

