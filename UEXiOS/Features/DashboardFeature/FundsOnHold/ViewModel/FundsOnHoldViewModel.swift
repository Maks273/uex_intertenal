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
    @Published private(set) var loadingState: LoadingState = .idle
    @Published private(set) var errorMessage: String?

    let api: APIManagerProtocol

    /// currency_id → code (e.g. 1 → "USD") from getCurrencies / BalanceCacheManager
    private var currencyCodeById: [Int: String] = [:]

    init(api: APIManagerProtocol) {
        self.api = api
    }

    func load() async {
        guard loadingState != .loading else { return }
        loadingState = .loading

        do {
            await loadCurrencyCodeMap()
            let response = try await api.getUexHolds()
            apply(response: response)
            errorMessage = nil
            loadingState = .success
        } catch {
            errorMessage = "Failed to load holds."
            loadingState = .failure
        }
    }

    private func loadCurrencyCodeMap() async {
        var list: [CurrencyDetail]? = await BalanceCacheManager.shared.getCachedCurrencies()
        if list == nil {
            if let container = try? await api.getCurrencies() {
                list = container.data
                await BalanceCacheManager.shared.cacheCurrencies(container.data)
            }
        }
        currencyCodeById = Dictionary(uniqueKeysWithValues: (list ?? []).map { ($0.id, $0.code) })
    }

    private func apply(response: UexHoldsResponse) {
        let totalUsd = response.data.totalAmountUsd?.value
            ?? response.data.totalAmount?.value
            ?? Decimal(0)
        totalAmountText = "$" + (NumberFormatterCache.amount.string(from: totalUsd as NSDecimalNumber) ?? "0.00")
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
            description: description,
            entities: hold.items ?? []
        )
    }

    private func amountText(for hold: UexHoldItem) -> String {
        // Flat API (GET /api/holds): amount + currency_id
        if let amountValue = hold.amount?.value {
            let code = currencyCode(for: hold.currencyId?.value)
            let formatted = NumberFormatterCache.amount.string(from: amountValue as NSDecimalNumber) ?? "0"
            return formatted + " " + code
        }

//        if let currency = hold.currencies?.first {
//            let amountValue = currency.amount?.value
//                ?? currency.usdAmount?.value
//                ?? Decimal(0)
//            let code = currency.currencyCode
//                ?? currency.currencyTo
//                ?? currency.currencyFrom
//                ?? "USD"
//            let formatted = NumberFormatterCache.amount.string(from: amountValue as NSDecimalNumber) ?? "0"
//            return formatted + " " + code
//        }

        if let totalUsd = hold.totalAmountUsd?.value {
            return (NumberFormatterCache.amount.string(from: totalUsd as NSDecimalNumber) ?? "0.00") + " USD"
        }

        return "0.00 USD"
    }

    private func currencyCode(for currencyId: Int?) -> String {
        guard let id = currencyId else { return "USD" }
        return currencyCodeById[id] ?? "USD"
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
                "Deposit",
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

}
