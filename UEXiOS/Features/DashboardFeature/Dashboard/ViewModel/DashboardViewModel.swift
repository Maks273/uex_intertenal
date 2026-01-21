//
//  DashboardViewModel.swift
//  UEXiOS
//
//  Created by Maks Paidych on 27.11.2025.
//

import Foundation
import Combine

@MainActor class DashboardViewModel: ObservableObject {
    @Published private(set) var totalBalanceText: String = "$0.00"
    @Published private(set) var onHoldText: String = "On hold: $0.00 · 0 reasons"
    @Published private(set) var isBalanceHidden: Bool = false
    @Published private(set) var balanceHistory: [BalanceChartPoint] = []
    @Published private(set) var isHistoryLoading: Bool = false
    @Published private(set) var historyChangePercentText: String = "0.00%"
    @Published private(set) var historyChangePercentValue: Decimal = 0
    @Published private(set) var historyChangeAmountText: String = "0.00 USD"
    @Published private(set) var historyChangeIsPositive: Bool = false
    @Published var selectedHistoryInterval: BalanceHistoryInterval = .year
    @Published var showUexcBanner: Bool = true
    @Published var showRatingOverlay: Bool = false
    @Published var rating: Int = 0
    @Published var ratingNote: String = ""
    @Published var showExpandedChart: Bool = false
    @Published var showFundsOnHold: Bool = false
    let feedbackType: Int = 2
    
    let api: APIManagerProtocol
    private let cacheManager = BalanceCacheManager.shared
    private var totalBalanceValue: Decimal = 0
    private var onHoldTotalValue: Decimal = 0
    private var onHoldCountValue: Int = 0
    
    init(api: APIManagerProtocol) {
        self.api = api
    }
    
    func loadHeaderData() async {
        var enrichedBalances: [Balance]? = nil
        var cachedBalances: [Balance]? = nil

        if await cacheManager.hasValidCache {
            cachedBalances = await cacheManager.getCachedBalances()
        }

        do {
            async let balancesResponse = api.getBalances()
            async let currenciesResponse = api.getCurrencies()
            let (balancesResult, currenciesResult) = try await (balancesResponse, currenciesResponse)

            let freshBalances = buildEnrichedBalances(
                balances: balancesResult.data,
                currencies: currenciesResult.data
            )
            await cacheManager.cacheBalances(freshBalances)
            await cacheManager.cacheCurrencies(currenciesResult.data)
            enrichedBalances = freshBalances
        } catch {
            enrichedBalances = cachedBalances
        }

        if let finalBalances = enrichedBalances {
            let totalUsd = sumBaseBalancesUsd(from: finalBalances)
            totalBalanceValue = totalUsd
        }

        do {
            let holdsResult = try await api.getUexHolds()
            onHoldTotalValue = holdsResult.data.totalAmountUsd?.value
                ?? holdsResult.data.totalAmount?.value
                ?? Decimal(0)
            onHoldCountValue = holdsResult.data.holds?.count ?? 0
        } catch {
            // Keep previous on-hold text if holds API fails
        }

        updateDisplayTexts()
        await loadBalanceHistory(interval: selectedHistoryInterval)
    }
    
    func loadBalanceHistory(interval: BalanceHistoryInterval) async {
        isHistoryLoading = true
        selectedHistoryInterval = interval
        defer { isHistoryLoading = false }
        do {
            let historyResult = try await api.getBalanceHistory(interval: interval.rawValue)
            var points = historyResult.data.map { BalanceChartPoint(date: $0.date, value: $0.value) }
            points.sort { $0.date < $1.date }
            updateHistorySummary(firstValue: points.first?.value, currentValue: totalBalanceValue)
            points.append(BalanceChartPoint(date: Date(), value: totalBalanceValue))
            balanceHistory = points
        } catch {
            updateHistorySummary(firstValue: nil, currentValue: totalBalanceValue)
            balanceHistory = [BalanceChartPoint(date: Date(), value: totalBalanceValue)]
        }
    }

    func handleBalanceHistoryAppear() {
        guard balanceHistory.isEmpty else { return }
        Task {
            await loadBalanceHistory(interval: selectedHistoryInterval)
        }
    }

    func selectHistoryInterval(_ interval: BalanceHistoryInterval) {
        Task {
            await loadBalanceHistory(interval: interval)
        }
    }

    func toggleBalanceVisibility() {
        isBalanceHidden.toggle()
        updateDisplayTexts()
    }

    func handleExchangeStepChange(
        currentStep: Int,
        checkFeedback: @escaping () async -> Bool
    ) async {
        if currentStep == 3 {
            let alreadySubmitted = await checkFeedback()
            showRatingOverlay = !alreadySubmitted
        } else if currentStep == 1 {
            resetRating()
        }
    }

    func resetRating() {
        showRatingOverlay = false
        rating = 0
        ratingNote = ""
    }

    func toggleExpandedChart() {
        showExpandedChart.toggle()
    }

    func collapseExpandedChart() {
        showExpandedChart = false
    }

    func presentFundsOnHold() {
        showFundsOnHold = true
    }
    
    private func updateDisplayTexts() {
        if isBalanceHidden {
            totalBalanceText = "***"
            onHoldText = "***"
            return
        }

        totalBalanceText = "$" + formatUsd(totalBalanceValue)
        onHoldText = "On hold: $" + formatUsd(onHoldTotalValue) + " · \(onHoldCountValue) reasons"
    }
    
    private func decimalValue(from string: String) -> Decimal? {
        let sanitized = string
            .replacingOccurrences(of: ",", with: "")
            .replacingOccurrences(of: " ", with: "")
        return Decimal(string: sanitized, locale: Locale(identifier: "en_US_POSIX"))
    }
    
    private func formatUsd(_ value: Decimal) -> String {
        FormatterCache.usd.string(from: value as NSDecimalNumber) ?? "0.00"
    }

    private func formatPercent(_ value: Decimal) -> String {
        FormatterCache.percent.string(from: value as NSDecimalNumber) ?? "0.00"
    }

    private func updateHistorySummary(firstValue: Decimal?, currentValue: Decimal) {
        guard let first = firstValue else {
            historyChangePercentText = "0.00%"
            historyChangePercentValue = 0
            historyChangeAmountText = "0.00 USD"
            historyChangeIsPositive = false
            return
        }

        let delta = currentValue - first
        historyChangeIsPositive = delta >= 0
        let absoluteDelta = delta < 0 ? -delta : delta
        let percent: Decimal
        if first == 0 {
            percent = 0
        } else {
            percent = (delta / first) * 100
        }

        let percentText = formatPercent(percent < 0 ? -percent : percent)
        historyChangePercentValue = percent
        historyChangePercentText = (historyChangeIsPositive ? "+" : "-") + percentText + "%"
        historyChangeAmountText = (historyChangeIsPositive ? "+" : "-") + formatUsd(absoluteDelta) + " USD"
    }

    private func buildEnrichedBalances(
        balances: [BalanceResponse],
        currencies: [CurrencyDetail]
    ) -> [Balance] {
        let currencyDict = Dictionary(uniqueKeysWithValues: currencies.map { ($0.id, $0) })
        var enriched: [Balance] = []

        for balanceResponse in balances {
            guard let currency = currencyDict[balanceResponse.currencyId] else {
                continue
            }

            if currency.type == "fiat" && currency.isBase == false {
                continue
            }

            let enrichedCurrency = BalanceCurrency(
                id: currency.id,
                name: currency.name,
                code: currency.code,
                symbol: currency.symbol,
                decimal: currency.decimal,
                logo: currency.logo,
                type: currency.type,
                isBase: currency.isBase,
                network: currency.network,
                chainIcon: currency.chain?.icon,
                chainTitle: currency.chain?.title,
                chainShortName: currency.chain?.shortName
            )

            let enrichedBalance = Balance(
                id: balanceResponse.currencyId,
                balance: balanceResponse.balance,
                balanceUsd: balanceResponse.balanceUsd,
                sort: balanceResponse.sort,
                currency: enrichedCurrency,
                address: balanceResponse.address
            )
            enriched.append(enrichedBalance)
        }

        return enriched
    }

    private func sumBaseBalancesUsd(from balances: [Balance]) -> Decimal {
        balances.reduce(Decimal(0)) { partial, balance in
            guard balance.currency.isBase == true,
                  let balanceUsd = decimalValue(from: balance.balanceUsd) else {
                return partial
            }
            return partial + balanceUsd
        }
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

        static let percent: NumberFormatter = {
            let formatter = NumberFormatter()
            formatter.numberStyle = .decimal
            formatter.usesGroupingSeparator = false
            formatter.minimumFractionDigits = 2
            formatter.maximumFractionDigits = 2
            formatter.locale = Locale(identifier: "en_US_POSIX")
            return formatter
        }()
    }
}
