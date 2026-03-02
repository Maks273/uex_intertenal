//
//  CashWalletsViewModel.swift
//  UEXiOS
//
//  Created by Maks Paidych on 21.01.2026.
//

import Foundation
import Combine
import SwiftUI

enum CashWalletsFilter: String, CaseIterable, Identifiable {
    case all = "All"
//    case favorite = "Favorite"
    case crypto = "Crypto"
    case fiat = "Fiat"
    case commodities = "Commodities"
    
    var id: String { rawValue }
}

@MainActor class CashWalletsViewModel: ObservableObject {
    @Published private(set) var totalBalanceText: String = "$0.00"
    @Published private(set) var onHoldText: String = "On hold: $0.00 · 0 reasons"
    @Published private(set) var isBalanceHidden: Bool = false
    @Published private(set) var balanceHistory: [BalanceChartPoint] = []
    @Published private(set) var historyChangePercentText: String = "0.00%"
    @Published private(set) var historyChangePercentValue: Decimal = 0
    @Published private(set) var historyChangeAmountText: String = "0.00 USD"
    @Published private(set) var historyChangeIsPositive: Bool = false
    @Published private(set) var balances: [Balance] = []
    @Published private(set) var loadingState: LoadingState = .idle
    @Published var selectedHistoryInterval: BalanceHistoryInterval = .year
    @Published var selectedFilter: CashWalletsFilter = .all
    @Published var searchText: String = ""
    @Published var showFundsOnHold: Bool = false
    @Published var showExpandedChart: Bool = false
    @Published private(set) var holdAmountByCurrencyId: [Int: Decimal] = [:]
    @Published private(set) var appearedWalletIds: Set<Int> = []
    
    let api: APIManagerProtocol
    private let repository: BalancesRepository
    private var totalBalanceValue: Decimal = 0
    private var onHoldTotalValue: Decimal = 0
    private var onHoldCountValue: Int = 0
    private var favoriteCurrencyIds: Set<Int> = []
    private var cancellables = Set<AnyCancellable>()
    
    init(api: APIManagerProtocol) {
        self.api = api
        self.repository = BalancesRepository(api: api)
        
        $selectedHistoryInterval
            .removeDuplicates()
            .dropFirst()
            .sink { [weak self] interval in
                guard let self else { return }
                Task {
                    await self.loadBalanceHistory(interval: interval)
                }
            }
            .store(in: &cancellables)
    }
    
    var filteredBalances: [Balance] {
        var items = balances.filter { $0.currency.isBase != false }
        
        switch selectedFilter {
        case .all:
            break
//        case .favorite:
//            items = items.filter { favoriteCurrencyIds.contains($0.id) }
        case .crypto:
            items = items.filter { balance in
                let type = (balance.currency.type ?? "").lowercased()
                let isFiat = type == "fiat"
                let isMetal = type == "metal" || (balance.currency.chainShortName ?? "").uppercased() == "METAL"
                return !isFiat && !isMetal
            }
        case .fiat:
            items = items.filter { ($0.currency.type ?? "").lowercased() == "fiat" }
        case .commodities:
            items = items.filter { balance in
                let type = (balance.currency.type ?? "").lowercased()
                return type == "metal" || (balance.currency.chainShortName ?? "").uppercased() == "METAL"
            }
        }
        
        if !searchText.isEmpty {
            let query = searchText.lowercased()
            items = items.filter {
                $0.currency.code.lowercased().contains(query)
                || $0.currency.name.lowercased().contains(query)
            }
        }
        
        return items.sorted { $0.sort < $1.sort }
    }
    
    func load(retrying: Bool = false) async {
        guard loadingState != .loading else { return }
        loadingState = .loading

        if let finalBalances = await repository.loadEnrichedBalances() {
            balances = finalBalances
            totalBalanceValue = sumBaseBalancesUsd(from: finalBalances)
        } else if !retrying {
            loadingState = .idle
            Task { @MainActor in
                try? await Task.sleep(nanoseconds: 600_000_000)
                await self.load(retrying: true)
            }
            return
        }

        if let holds = await repository.loadHolds() {
            onHoldTotalValue = holds.totalAmountUsd
                ?? holds.totalAmount
                ?? Decimal(0)
            onHoldCountValue = holds.holds.count
            holdAmountByCurrencyId = Self.buildHoldAmountMap(from: holds.holds)
        }
        
        updateDisplayTexts()
        await loadBalanceHistory(interval: selectedHistoryInterval)
        loadingState = .success
        appearedWalletIds = []
    }

    /// Call when a wallet row appears on screen; schedules staggered animation from ViewModel.
    func recordWalletAppearance(balanceId: Int) {
        guard !appearedWalletIds.contains(balanceId) else { return }
        let index = filteredBalances.firstIndex(where: { $0.id == balanceId }) ?? 0
        let delay = min(Double(index) * 0.03, 0.25)
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in
            guard let self else { return }
            withAnimation(Animation.easeOut(duration: 0.35)) {
                self.appearedWalletIds.insert(balanceId)
            }
        }
    }
    
    func toggleBalanceVisibility() {
        isBalanceHidden.toggle()
        updateDisplayTexts()
    }
    
    func presentFundsOnHold() {
        showFundsOnHold = true
    }
    
    func toggleExpandedChart() {
        showExpandedChart.toggle()
    }
    
    func collapseExpandedChart() {
        showExpandedChart = false
    }
    
    func handleBalanceHistoryAppear() {
        guard balanceHistory.isEmpty else { return }
        Task {
            await loadBalanceHistory(interval: selectedHistoryInterval)
        }
    }
    
    
    
    func formattedBalanceText(for balance: Balance) -> String {
        if let value = decimalValue(from: balance.balance), value == 0 {
            return "0"
        }
        return balance.balance.formattedDecimal(
            precision: balance.currency.decimal,
            usesGroupingSeparator: true
        )
    }

    func formattedHoldText(for balance: Balance) -> String? {
        guard let holdAmount = holdAmountByCurrencyId[balance.id], holdAmount > 0 else {
            return nil
        }
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.usesGroupingSeparator = true
        formatter.minimumFractionDigits = 0
        formatter.maximumFractionDigits = balance.currency.decimal
        formatter.locale = Locale(identifier: "en_US_POSIX")
        let holdText = formatter.string(from: holdAmount as NSDecimalNumber) ?? "\(holdAmount)"
        return balance.currency.symbol + holdText  + " " + "on hold"
    }
    
    private func loadBalanceHistory(interval: BalanceHistoryInterval) async {
        do {
            selectedHistoryInterval = interval
            let historyResult = try await api.getBalanceHistory(interval: interval.rawValue)
            var points = historyResult.data.map { BalanceChartPoint(date: $0.date, value: $0.value, currency: "USD") }
            points.sort { $0.date < $1.date }
            updateHistorySummary(firstValue: points.first?.value, currentValue: totalBalanceValue)
            points.append(BalanceChartPoint(date: Date(), value: totalBalanceValue, currency: "USD"))
            balanceHistory = points
        } catch {
            updateHistorySummary(firstValue: nil, currentValue: totalBalanceValue)
            balanceHistory = [BalanceChartPoint(date: Date(), value: totalBalanceValue, currency: "USD")]
        }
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
        NumberFormatterCache.usd.string(from: value as NSDecimalNumber) ?? "0.00"
    }
    
    private func formatPercent(_ value: Decimal) -> String {
        NumberFormatterCache.percent.string(from: value as NSDecimalNumber) ?? "0.00"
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
    
    private func sumBaseBalancesUsd(from balances: [Balance]) -> Decimal {
        balances.reduce(Decimal(0)) { partial, balance in
            guard balance.currency.isBase == true,
                  let balanceUsd = decimalValue(from: balance.balanceUsd) else {
                return partial
            }
            return partial + balanceUsd
        }
    }

    private static func buildHoldAmountMap(from holds: [UexHoldItem]?) -> [Int: Decimal] {
        var map: [Int: Decimal] = [:]
        for hold in holds ?? [] {
            if let cid = hold.currencyId?.value, let amount = hold.amount?.value {
                map[cid, default: 0] += amount
            }
            for currency in hold.currencies ?? [] {
                guard let currencyId = currency.currencyId?.value else { continue }
                let amount = currency.amount?.value
                    ?? currency.usdAmount?.value
                    ?? Decimal(0)
                map[currencyId, default: 0] += amount
            }
        }
        return map
    }
    
}

extension CashWalletsViewModel: BalanceHistoryProviding {}
