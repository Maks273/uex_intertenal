//
//  BalanceCacheManager.swift
//  UEXiOS
//
//  Created by Maks Paidych on 09.01.2026.
//

import Foundation

actor BalanceCacheManager {
    static let shared = BalanceCacheManager()
    
    private var cachedBalances: [Balance]?
    private var cachedCurrencies: [CurrencyDetail]?
    private var cachedHolds: [UexHoldItem]?
    private var cachedHoldsTotals: (totalAmount: Decimal?, totalAmountUsd: Decimal?)?
    private var cachedHoldsTimestamp: Date?
    private var cacheTimestamp: Date?
    private let cacheValidityDuration: TimeInterval = 300 // 5 minutes
    private let holdsCacheValidityDuration: TimeInterval = 120 // 2 minutes
    
    private init() {}
    
    var hasValidCache: Bool {
        guard let timestamp = cacheTimestamp else { return false }
        return Date().timeIntervalSince(timestamp) < cacheValidityDuration
    }
    
    func getCachedBalances() -> [Balance]? {
        guard hasValidCache else { return nil }
        return cachedBalances
    }
    
    func getCachedCurrencies() -> [CurrencyDetail]? {
        guard hasValidCache else { return nil }
        return cachedCurrencies
    }
    
    func hasValidHoldsCache() -> Bool {
        guard let timestamp = cachedHoldsTimestamp else { return false }
        return Date().timeIntervalSince(timestamp) < holdsCacheValidityDuration
    }
    
    func getCachedHolds() -> (holds: [UexHoldItem], totalAmount: Decimal?, totalAmountUsd: Decimal?)? {
        guard hasValidHoldsCache(),
              let holds = cachedHolds else { return nil }
        return (holds, cachedHoldsTotals?.totalAmount, cachedHoldsTotals?.totalAmountUsd)
    }
    
    func cacheBalances(_ balances: [Balance]) {
        cachedBalances = balances
        cacheTimestamp = Date()
    }
    
    func cacheCurrencies(_ currencies: [CurrencyDetail]) {
        cachedCurrencies = currencies
        cacheTimestamp = Date()
    }
    
    func cacheHolds(
        holds: [UexHoldItem],
        totalAmount: Decimal?,
        totalAmountUsd: Decimal?
    ) {
        cachedHolds = holds
        cachedHoldsTotals = (totalAmount, totalAmountUsd)
        cachedHoldsTimestamp = Date()
    }
    
    func clearCache() {
        cachedBalances = nil
        cachedCurrencies = nil
        cacheTimestamp = nil
        cachedHolds = nil
        cachedHoldsTotals = nil
        cachedHoldsTimestamp = nil
    }
}

