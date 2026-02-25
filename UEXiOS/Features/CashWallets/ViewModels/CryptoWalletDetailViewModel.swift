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
    case hold = "Hold"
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
                        return BalanceChartPoint(date: date, value: pt.value)
                    }
                    .sorted { $0.date < $1.date }
                if mapped.isEmpty {
                    let startDate = Calendar.current.date(byAdding: .day, value: -1, to: Date()) ?? Date()
                    chartPoints = [
                        BalanceChartPoint(date: startDate, value: startPrice),
                        BalanceChartPoint(date: Date(), value: nowPrice)
                    ].sorted { $0.date < $1.date }
                } else {
                    chartPoints = mapped
                }
            } else {
                let startDate = Calendar.current.date(byAdding: .day, value: -1, to: Date()) ?? Date()
                chartPoints = [
                    BalanceChartPoint(date: startDate, value: startPrice),
                    BalanceChartPoint(date: Date(), value: nowPrice)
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
            BalanceChartPoint(date: startDate, value: value),
            BalanceChartPoint(date: now, value: value)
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
            holdsForCurrency = response.data.holds ?? []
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
}
