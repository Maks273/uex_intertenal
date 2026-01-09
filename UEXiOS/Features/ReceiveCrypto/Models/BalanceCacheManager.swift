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
    private var cacheTimestamp: Date?
    private let cacheValidityDuration: TimeInterval = 300 // 5 minutes
    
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
    
    func cacheBalances(_ balances: [Balance]) {
        cachedBalances = balances
        cacheTimestamp = Date()
    }
    
    func cacheCurrencies(_ currencies: [CurrencyDetail]) {
        cachedCurrencies = currencies
        cacheTimestamp = Date()
    }
    
    func clearCache() {
        cachedBalances = nil
        cachedCurrencies = nil
        cacheTimestamp = nil
    }
}

