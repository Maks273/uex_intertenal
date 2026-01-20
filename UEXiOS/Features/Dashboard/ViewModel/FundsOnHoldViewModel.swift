//
//  FundsOnHoldViewModel.swift
//  UEXiOS
//
//  Created by Maks Paidych on 21.01.2026.
//

import Foundation
import Combine

@MainActor class FundsOnHoldViewModel: ObservableObject {
    @Published private(set) var totalAmountText: String = "$0.00"
    @Published private(set) var items: [HoldItemViewData] = []
    @Published private(set) var isLoading: Bool = false
    @Published private(set) var errorMessage: String?

    let api: APIManagerProtocol

    init(api: APIManagerProtocol) {
        self.api = api
    }

    func load() async {
        guard !isLoading else { return }
        isLoading = true
        defer { isLoading = false }

        do {
            let response = try await api.getUexHolds()
            apply(response: response)
            errorMessage = nil
        } catch {
            errorMessage = "Failed to load holds."
        }
    }

    private func apply(response: UexHoldsResponse) {
        let totalUsd = response.data.totalAmountUsd?.value
            ?? response.data.totalAmount?.value
            ?? Decimal(0)
        totalAmountText = "$" + (FormatterCache.usd.string(from: totalUsd as NSDecimalNumber) ?? "0.00")
        items = (response.data.holds ?? []).map { mapHold($0) }
    }

    private func mapHold(_ hold: UexHoldItem) -> HoldItemViewData {
        let (title, description) = titleAndDescription(for: hold.typeName)
        let amountText = amountText(for: hold)
        let processingTimeText = processingTimeText(for: hold.holdDays?.value)

        return HoldItemViewData(
            id: UUID().uuidString,
            title: title,
            amountText: amountText,
            processingTimeText: processingTimeText,
            description: description
        )
    }

    private func amountText(for hold: UexHoldItem) -> String {
        if let currency = hold.currencies?.first {
            let amountValue = currency.amount?.value
                ?? currency.usdAmount?.value
                ?? Decimal(0)
            let code = currency.currencyCode
                ?? currency.currencyTo
                ?? currency.currencyFrom
                ?? "USD"
            let amountText = FormatterCache.amount.string(from: amountValue as NSDecimalNumber) ?? "0"
            return amountText + " " + code
        }

        if let totalUsd = hold.totalAmountUsd?.value {
            return (FormatterCache.usd.string(from: totalUsd as NSDecimalNumber) ?? "0.00") + " USD"
        }

        return "0.00 USD"
    }

    private func processingTimeText(for holdDays: Int?) -> String {
        guard let days = holdDays, days > 0 else {
            return "up to 1-3 days"
        }
        if days == 1 {
            return "1 day"
        }
        return "\(days) days"
    }

    private func titleAndDescription(for typeName: String?) -> (String, String) {
        let normalized = (typeName ?? "").uppercased()
        if normalized.contains("CARD") {
            return (
                "Deposit Visa/Mastercard",
                "Funds are on hold while the card payment is being processed and verified."
            )
        }
        if normalized.contains("BONUS") {
            return (
                "Referral Bonus",
                "Referral bonus funds are on hold until eligibility conditions are met."
            )
        }
        if normalized.contains("UEX") {
            return (
                "Sale of $UEX coins for USD",
                "Funds are on hold while the $UEX-to-USD conversion is being settled."
            )
        }

        let fallbackTitle = (typeName ?? "Hold")
            .replacingOccurrences(of: "_", with: " ")
            .capitalized
        return (fallbackTitle, "Funds are on hold while the operation is being processed.")
    }

    private enum FormatterCache {
        static let usd: NumberFormatter = {
            let formatter = NumberFormatter()
            formatter.numberStyle = .decimal
            formatter.usesGroupingSeparator = true
            formatter.minimumFractionDigits = 2
            formatter.maximumFractionDigits = 2
            formatter.locale = Locale(identifier: "en_US_POSIX")
            return formatter
        }()

        static let amount: NumberFormatter = {
            let formatter = NumberFormatter()
            formatter.numberStyle = .decimal
            formatter.usesGroupingSeparator = true
            formatter.minimumFractionDigits = 0
            formatter.maximumFractionDigits = 8
            formatter.locale = Locale(identifier: "en_US_POSIX")
            return formatter
        }()
    }
}

struct HoldItemViewData: Identifiable {
    let id: String
    let title: String
    let amountText: String
    let processingTimeText: String
    let description: String
}

