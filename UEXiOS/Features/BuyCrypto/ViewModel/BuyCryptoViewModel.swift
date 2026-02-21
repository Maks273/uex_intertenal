//
//  BuyCryptoViewModel.swift
//  UEXiOS
//

import Foundation
import Combine

/// ViewModel for Buy Crypto flow. UI-only; no API calls. Optional api used when reusing Exchange complete screen.
final class BuyCryptoViewModel: ObservableObject {
    /// Optional; when showing Purchase Complete screen we pass it to ExchangeViewModel. For Previews can be nil.
    var api: APIManagerProtocol?

    // MARK: - You pay / You receive
    @Published var payAmount: String = "250.00"
    @Published var payCurrency: String = "USD"
    @Published var receiveAmount: String = "249.12"
    @Published var receiveCryptoCode: String = "USDT"
    var receiveCryptoLogoUrl: URL?

    // MARK: - Rate (mock)
    @Published var rateText: String = "Rate: 1 USD = 0.997 USDT"
    @Published var rateUpdatedText: String = "Updated 9s ago"

    // MARK: - Payment method
    @Published var selectedPaymentMethod: BuyCryptoPaymentMethodItem?
    @Published var payWithBalanceSelected: Bool = false
    /// USD balance for "Pay with balance" (mock). When 0, show "Deposit funds".
    @Published var usdBalanceAmount: Decimal = 0
    @Published var showPaymentMethodSheet: Bool = false

    // MARK: - Fee
    @Published var feePaymentOption: BuyCryptoFeePaymentOption = .usd
    @Published var totalFeeText: String = "$3.10"
    @Published var totalChargedText: String = "$253.10"
    @Published var showFeeInfoBanner: Bool = true

    // MARK: - Navigation
    @Published var step: BuyCryptoStep = .input

    /// Payment methods list (mock).
    let paymentMethodItems: [BuyCryptoPaymentMethodItem] = [
        BuyCryptoPaymentMethodItem(id: "card", title: "Bank Card", subtitle: "Visa/Mastercard", feeText: "0.8 USD"),
        BuyCryptoPaymentMethodItem(id: "zelle", title: "Zelle", subtitle: nil, feeText: "1 USD"),
        BuyCryptoPaymentMethodItem(id: "paypal", title: "PayPal", subtitle: nil, feeText: "0.8 USD")
    ]

    var selectedPaymentMethodTitle: String {
        if payWithBalanceSelected {
            return "USD Balance"
        }
        return selectedPaymentMethod?.title ?? "Choose payment method"
    }

    var youPaySummaryText: String {
        "$\(payAmount)"
    }

    var youReceiveSummaryText: String {
        "\(receiveAmount) \(receiveCryptoCode)"
    }

    var minMaxHintText: String {
        "Min $20 - Max $5,000"
    }

    /// USD balance text for sheet: "$0.00 available" or "1000 USD available".
    var usdBalanceDisplayText: String {
        if usdBalanceAmount <= 0 {
            return "$0.00 available"
        }
        return "\(usdBalanceAmount) USD available"
    }

    var hasUsdBalance: Bool {
        usdBalanceAmount > 0
    }

    // MARK: - Actions (business logic, UI-only)

    func tapMax() {
        payAmount = "5000.00"
    }

    func selectPaymentMethod(_ item: BuyCryptoPaymentMethodItem) {
        selectedPaymentMethod = item
        payWithBalanceSelected = false
        showPaymentMethodSheet = false
    }

    func selectPayWithBalance() {
        guard hasUsdBalance else { return }
        payWithBalanceSelected = true
        selectedPaymentMethod = nil
        showPaymentMethodSheet = false
    }

    func dismissFeeInfoBanner() {
        showFeeInfoBanner = false
    }

    func toggleFeePayment(to option: BuyCryptoFeePaymentOption) {
        feePaymentOption = option
    }

    func openPaymentMethodSheet() {
        showPaymentMethodSheet = true
    }

    func closePaymentMethodSheet() {
        showPaymentMethodSheet = false
    }

    /// Called when user taps "Deposit funds" in the payment method sheet (zero balance). Close sheet; caller can navigate to deposit.
    func depositFundsTapped() {
        showPaymentMethodSheet = false
    }

    func reviewOrder() {
        step = .confirm
    }

    func confirmAndPay() {
        step = .complete
    }

    func backFromConfirm() {
        step = .input
    }

    /// Rate lock countdown text, e.g. "00:27".
    var rateLockText: String {
        "00:27"
    }

    /// For confirm screen: payment method label.
    var paymentMethodLabel: String {
        if payWithBalanceSelected {
            return "USD Balance"
        }
        return selectedPaymentMethod?.title ?? "—"
    }

    /// For confirm: "Visa / Mastercard" style.
    var paymentMethodDetailLabel: String {
        if payWithBalanceSelected {
            return "Balance"
        }
        return selectedPaymentMethod?.subtitle ?? ""
    }
}

enum BuyCryptoStep {
    case input
    case confirm
    case complete
}
