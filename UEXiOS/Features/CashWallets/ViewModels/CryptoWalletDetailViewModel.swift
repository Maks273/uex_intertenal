//
//  CryptoWalletDetailViewModel.swift
//  UEXiOS
//

import Foundation
import Combine

enum WalletDetailType: String {
    case crypto
    case fiat
    case commodities
}

enum CryptoWalletDetailTab: String, CaseIterable, Identifiable {
    case history = "History"
    case about = "About"
    case hold = "Hold History"
    var id: String { rawValue }
}

enum CryptoWalletChartInterval: String, CaseIterable, Identifiable {
    case oneHour = "1h"
    case oneWeek = "1w"
    case oneMonth = "1m"
    case oneYear = "1y"
    case all = "all_time"
    var id: String { rawValue }
}

@MainActor
final class CryptoWalletDetailViewModel: ObservableObject {
    let balance: Balance
    let api: APIManagerProtocol

    @Published private(set) var chartPoints: [BalanceChartPoint] = []
    @Published var selectedChartInterval: CryptoWalletChartInterval = .oneWeek
    @Published private(set) var priceText: String = "$0.00"
    @Published private(set) var changePercentText: String = "0%"
    @Published private(set) var changeIsPositive: Bool = true

    @Published private(set) var transactions: [Transaction] = []
    @Published private(set) var transactionsLoading: Bool = false
    @Published private(set) var hasNextPage: Bool = false
    @Published var selectedTab: CryptoWalletDetailTab = .history

    @Published private(set) var holdsForCurrency: [UexHoldItem] = []
    @Published private(set) var holdsLoading: Bool = false

    @Published private(set) var aboutInfo: CoinmarketcapInfoData?
    @Published private(set) var aboutLoading: Bool = false

    @Published private(set) var chartLoading: Bool = false
    @Published private(set) var metadata: TransactionMetadata?

    private var currentPage = 1
    private let perPage = 10
    private var loadTask: Task<Void, Never>?

    var currencyId: Int { balance.id }
    var currencyCode: String { balance.currency.code }
    var currencyName: String { balance.currency.name }

    /// Wallet type from balance.currency.type ("crypto", "fiat", "commodities", "metal"). API uses "metal" for XAU/XAG. Defaults to .crypto.
    var walletDetailType: WalletDetailType {
        let t = (balance.currency.type ?? "").lowercased()
        if t == "fiat" { return .fiat }
        if t == "commodities" || t == "metal" { return .commodities }
        return .crypto
    }

    /// Tabs to show: fiat = History + Hold; crypto/commodities = History + About + Hold.
    var availableTabs: [CryptoWalletDetailTab] {
        switch walletDetailType {
        case .fiat:
            return [.history, .hold]
        case .crypto, .commodities:
            return [.history, .about, .hold]
        }
    }

    init(balance: Balance, api: APIManagerProtocol) {
        self.balance = balance
        self.api = api
        let type = (balance.currency.type ?? "").lowercased()
        if type == "fiat" {
            selectedTab = .history
        }
    }

    func loadAll() async {
        async let metadataTask: Void = loadMetadata()
        async let transactionsTask: Void = loadTransactions(append: false)
        async let holdsTask: Void = loadHolds()
        switch walletDetailType {
        case .fiat:
            _ = await (metadataTask, transactionsTask, holdsTask)
        case .crypto, .commodities:
            async let chartTask: Void = loadChart()
            async let aboutTask: Void = loadAbout()
            _ = await (metadataTask, chartTask, transactionsTask, holdsTask, aboutTask)
        }
    }

    private func loadMetadata() async {
        do {
            let response = try await api.getTransactionsMetadata()
            metadata = response.data
        } catch {
            metadata = nil
        }
    }

    func loadChart() async {
        chartLoading = true
        defer { chartLoading = false }
        do {
            let response = try await api.getCurrencyChangeByInterval(currencyId: currencyId, interval: selectedChartInterval.rawValue)
            guard let data = response.data else {
                applyFallbackPriceAndChart()
                return
            }
            let nowPrice = data.nowPriceDecimal
            let startPrice = data.priceByIntervalDecimal
            let changePercent = data.changePercent ?? "0.00"
            priceText = "$" + (NSDecimalNumber(decimal: startPrice).stringValue)
            let pctTrimmed = changePercent.trimmingCharacters(in: .whitespaces)
            let suffix = pctTrimmed.contains("%") ? "" : "%"
            if pctTrimmed.hasPrefix("-") {
                changePercentText = pctTrimmed + suffix
            } else if pctTrimmed == "0" || pctTrimmed == "0.00" {
                changePercentText = pctTrimmed + suffix
            } else {
                changePercentText = "+" + pctTrimmed + suffix
            }
            changeIsPositive = !pctTrimmed.hasPrefix("-") && pctTrimmed != "0" && pctTrimmed != "0.00"
            if let points = data.points, !points.isEmpty {
                let mapped = points
                    .compactMap { pt -> BalanceChartPoint? in
                        guard let date = pt.date else { return nil }
                        return BalanceChartPoint(date: date, value: pt.value, currency: currencyName)
                    }
                    .sorted { $0.date < $1.date }
                if mapped.isEmpty {
                    let startDate = Calendar.current.date(byAdding: .day, value: -1, to: Date()) ?? Date()
                    chartPoints = [
                        BalanceChartPoint(date: startDate, value: startPrice, currency: currencyName),
                        BalanceChartPoint(date: Date(), value: nowPrice, currency: currencyName)
                    ].sorted { $0.date < $1.date }
                } else {
                    chartPoints = mapped
                }
            } else {
                let startDate = Calendar.current.date(byAdding: .day, value: -1, to: Date()) ?? Date()
                chartPoints = [
                    BalanceChartPoint(date: startDate, value: startPrice, currency: currencyName),
                    BalanceChartPoint(date: Date(), value: nowPrice, currency: currencyName)
                ].sorted { $0.date < $1.date }
            }
        } catch {
            applyFallbackPriceAndChart()
        }
    }

    /// When chart API returns nil or fails, show price from balance and a flat chart so price section and chart still render (e.g. Tether USDt).
    private func applyFallbackPriceAndChart() {
        chartPoints = []
        guard walletDetailType != .fiat else { return }
        let balanceDecimal = Decimal(string: balance.balance) ?? 0
        let usdDecimal = Decimal(string: balance.balanceUsd) ?? 0
        if balanceDecimal > 0 {
            let unitPrice = usdDecimal / balanceDecimal
            priceText = "$" + (NSDecimalNumber(decimal: unitPrice).stringValue)
        } else if usdDecimal > 0 {
            priceText = "$" + (NSDecimalNumber(decimal: usdDecimal).stringValue)
        } else {
            priceText = "$0.00"
        }
        changePercentText = "0%"
        changeIsPositive = true
        let now = Date()
        let startDate = Calendar.current.date(byAdding: .day, value: -1, to: now) ?? now
        let value = Decimal(string: balance.balanceUsd) ?? 0
        chartPoints = [
            BalanceChartPoint(date: startDate, value: value, currency: currencyName),
            BalanceChartPoint(date: now, value: value, currency: currencyName)
        ].sorted { $0.date < $1.date }
    }

    func loadTransactions(append: Bool = false) async {
        if !append {
            loadTask?.cancel()
            transactionsLoading = true
            currentPage = 1
        }
        defer { if !append { transactionsLoading = false } }
        do {
            let response = try await api.getTransactions(
                page: currentPage,
                perPage: perPage,
                dateFrom: nil,
                dateTo: nil,
                currency: String(currencyId),
                status: nil,
                type: nil,
                paymentMethod: nil
            )
            if append {
                let newOnes = response.data.data.filter { t in !transactions.contains(where: { $0.id == t.id }) }
                transactions.append(contentsOf: newOnes)
            } else {
                transactions = response.data.data
            }
            hasNextPage = response.data.hasNextPage
        } catch {
            if !append { transactions = [] }
        }
    }

    func loadNextPage() async {
        guard hasNextPage, !transactionsLoading else { return }
        currentPage += 1
        await loadTransactions(append: true)
    }

    func loadHolds() async {
        holdsLoading = true
        defer { holdsLoading = false }
        do {
            let response = try await api.getUexHolds(currencyId: currencyId)
            let all = response.data.holds ?? []
            // Support flat API (amount + currency_id) and nested (currencies[]): keep holds that match this currency
            holdsForCurrency = all.filter { hold in
                if hold.currencyId?.value == currencyId { return true }
                return hold.currencies?.contains { $0.currencyId?.value == currencyId } == true
            }
        } catch {
            holdsForCurrency = []
        }
    }

    func loadAbout() async {
        aboutLoading = true
        defer { aboutLoading = false }
        do {
            let response = try await api.getCoinmarketcapInfo(currencyId: currencyId)
            aboutInfo = response.data
        } catch {
            aboutInfo = nil
        }
    }

    func selectChartInterval(_ interval: CryptoWalletChartInterval) {
        guard selectedChartInterval != interval else { return }
        selectedChartInterval = interval
        Task { await loadChart() }
    }

    private func updatePriceFromChart() {
        guard let last = chartPoints.last else {
            if let usd = Decimal(string: balance.balanceUsd), usd > 0 {
                priceText = "$" + (balance.balanceUsd.formattedDecimal(precision: 2, usesGroupingSeparator: true))
                changePercentText = "0%"
                changeIsPositive = true
            }
            return
        }
        let firstValue = chartPoints.first?.value ?? last.value
        let currentValue = last.value
        priceText = "$" + (NSDecimalNumber(decimal: currentValue).stringValue)
        if firstValue != 0 {
            let pct = ((currentValue - firstValue) / firstValue) * 100
            changePercentText = (pct >= 0 ? "+" : "") + (NSDecimalNumber(decimal: pct).stringValue) + "%"
            changeIsPositive = pct >= 0
        } else {
            changePercentText = "0%"
            changeIsPositive = true
        }
    }

    var balanceFormatted: String {
        balance.balance.formattedDecimal(precision: balance.currency.decimal, usesGroupingSeparator: true)
    }

    var balanceUsdFormatted: String {
        "$" + balance.balanceUsd.formattedDecimal(precision: 2, usesGroupingSeparator: true)
    }

    /// Total on-hold amount for this currency from holds, formatted as "X.XX CODE", or nil if none.
    var holdFormattedText: String? {
        var total: Decimal = 0
        for hold in holdsForCurrency {
            if hold.currencyId?.value == currencyId, let amount = hold.amount?.value {
                total += amount
            }
            for currency in hold.currencies ?? [] {
                guard currency.currencyId?.value == currencyId else { continue }
                total += currency.amount?.value ?? currency.usdAmount?.value ?? 0
            }
        }
        guard total > 0 else { return nil }
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.usesGroupingSeparator = true
        formatter.minimumFractionDigits = 0
        formatter.maximumFractionDigits = balance.currency.decimal
        formatter.locale = Locale(identifier: "en_US_POSIX")
        let str = formatter.string(from: total as NSDecimalNumber) ?? "\(total)"
        return str + " " + currencyCode
    }

    func transactionAmountText(_ transaction: Transaction) -> String {
        let totalValue = transaction.total
        let sign = totalValue.hasPrefix("-") ? "-" : "+"
        let absoluteValue = totalValue.hasPrefix("-") ? String(totalValue.dropFirst()) : totalValue
        let formatted = absoluteValue.formattedDecimal(precision: transaction.currency.decimal, usesGroupingSeparator: true)
        return "\(sign)\(formatted)"
    }

    func getTransactionTypeSVG(for transaction: Transaction) -> String? {
        transaction.transactionType.getSVGImage(metadata: metadata)
    }

    /// SVG from transactions/metadata icons keyed by hold.type (e.g. type 1 → Deposit icon, 99 → Referral Bonus). Use for hold list row to match design.
    func holdRowIconSVG(for hold: UexHoldItem) -> String? {
        guard let typeVal = hold.type?.value else { return nil }
        return metadata?.transactionTypeImages?[String(typeVal)]
    }

    // MARK: - Hold list row (no navigation indicator; whole cell opens detail)

    /// Title from BE: metadata.type[hold.type] (e.g. "Deposit", "Referral Bonus"). Fallback to typeName-based or "Hold".
    func holdRowTitle(for hold: UexHoldItem) -> String {
        if let typeVal = hold.type?.value,
           let label = metadata?.type?[String(typeVal)], !label.isEmpty {
            return label
        }
        let normalized = (hold.typeName ?? "").uppercased()
        if normalized.contains("CARD") { return "Deposit Visa/Mastercard" }
        if normalized.contains("BONUS") { return "Referral Bonus" }
        if normalized.contains("UEX") { return "Sale of $UEX coins for USD" }
        if normalized.contains("DELIVERY") || normalized.contains("GOLD") { return "Gold delivery" }
        if !normalized.isEmpty {
            return hold.typeName!.replacingOccurrences(of: "_", with: " ").capitalized
        }
        return "Hold"
    }

    func holdRowAmountText(for hold: UexHoldItem) -> String {
        if hold.currencyId?.value == currencyId, let amount = hold.amount?.value {
            let formatted = NumberFormatterCache.amount.string(from: amount as NSDecimalNumber) ?? "\(amount)"
            return formatted + " " + currencyCode
        }
        if let currency = hold.currencies?.first(where: { $0.currencyId?.value == currencyId }) {
            let amount = currency.amount?.value ?? currency.usdAmount?.value ?? 0
            let code = currency.currencyCode ?? currency.currencyTo ?? currency.currencyFrom ?? currencyCode
            let formatted = NumberFormatterCache.amount.string(from: amount as NSDecimalNumber) ?? "\(amount)"
            return formatted + " " + code
        }
        if let total = hold.totalAmountUsd?.value {
            return (NumberFormatterCache.usd.string(from: total as NSDecimalNumber) ?? "0.00") + " USD"
        }
        return "0.00 " + currencyCode
    }

    func holdRowDate(for hold: UexHoldItem) -> String? {
        guard let raw = hold.depositAt else { return nil }
        let withFraction = ISO8601DateFormatter()
        withFraction.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        let plain = ISO8601DateFormatter()
        plain.formatOptions = [.withInternetDateTime]
        guard let date = withFraction.date(from: raw) ?? plain.date(from: raw) else { return nil }
        let out = DateFormatter()
        out.dateStyle = .medium
        out.timeStyle = .short
        out.locale = Locale(identifier: "en_US_POSIX")
        return out.string(from: date)
    }

    /// Type-specific description for hold detail sheet (e.g. Referral bonus funds are on hold...). Uses typeName when available, else type id.
    func holdRowDescription(for hold: UexHoldItem) -> String? {
        let normalized = (hold.typeName ?? "").uppercased()
        if normalized.contains("CARD") {
            return "Funds are on hold while the card payment is being processed and verified."
        }
        if normalized.contains("BONUS") {
            return "Referral bonus funds are on hold until eligibility conditions are met."
        }
        if normalized.contains("UEX") {
            return "Funds are on hold while the $UEX-to-USD conversion is being settled."
        }
        if normalized.contains("DELIVERY") || normalized.contains("GOLD") {
            return "Gold is reserved and cannot be traded, exchanged, or transferred until delivery is completed."
        }
        if !normalized.isEmpty {
            return "Funds are on hold while the operation is being processed."
        }
        guard let typeVal = hold.type?.value else { return nil }
        switch typeVal {
        case 1: return "Funds are on hold while the card payment is being processed and verified."
        case 99: return "Referral bonus funds are on hold until eligibility conditions are met."
        default: return "Funds are on hold while the operation is being processed."
        }
    }

    /// Processing time string for hold detail (e.g. "up to 1-3 days", "3 days").
    func holdRowProcessingTime(for hold: UexHoldItem) -> String {
        guard let days = hold.holdDays?.value, days > 0 else { return "up to 1-3 days" }
        if days == 1 { return "1 day" }
        return "\(days) days"
    }

    /// Payment method for Deposit/card holds (e.g. "Visa/Mastercard"). Nil for non-deposit types.
    func holdRowPaymentMethod(for hold: UexHoldItem) -> String? {
        let normalized = (hold.typeName ?? "").uppercased()
        if normalized.contains("CARD") { return "Visa/Mastercard" }
        if hold.type?.value == 1 { return "Visa/Mastercard" }
        return nil
    }

    /// Whether this hold uses the "Assets reserved for delivery" detail UI (gold/delivery) or standard "Funds on hold".
    func holdDetailVariant(for hold: UexHoldItem) -> HoldDetailVariant {
        let normalized = (hold.typeName ?? "").uppercased()
        if normalized.contains("DELIVERY") || normalized.contains("GOLD") { return .assetsReserved }
        return .fundsOnHold
    }

    /// Asset label for delivery variant (e.g. "Gold (XAU)").
    func holdDeliveryAssetLabel(for hold: UexHoldItem) -> String {
        "\(currencyName) (\(currencyCode))"
    }

    /// Quantity text for delivery variant (e.g. "1 oz").
    func holdDeliveryQuantityText(for hold: UexHoldItem) -> String {
        let amt = hold.currencyId?.value == currencyId ? hold.amount?.value : hold.currencies?.first(where: { $0.currencyId?.value == currencyId })?.amount?.value ?? hold.currencies?.first?.amount?.value
        let value = amt ?? 0
        let formatted = NumberFormatterCache.amount.string(from: value as NSDecimalNumber) ?? "\(value)"
        return "\(formatted) oz"
    }

    /// Estimated delivery for delivery variant (e.g. "5-10 business days").
    func holdDeliveryEstimatedDelivery(for hold: UexHoldItem) -> String {
        "5-10 business days"
    }
}

enum HoldDetailVariant {
    case fundsOnHold
    case assetsReserved
}
