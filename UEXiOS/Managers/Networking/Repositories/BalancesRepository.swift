//
//  BalancesRepository.swift
//  UEXiOS
//
//  Created by Maks Paidych on 21.01.2026.
//

import Foundation

struct BalancesRepository {
    let api: APIManagerProtocol
    let cacheManager: BalanceCacheManager
    
    init(api: APIManagerProtocol, cacheManager: BalanceCacheManager = .shared) {
        self.api = api
        self.cacheManager = cacheManager
    }
    
    func loadEnrichedBalances() async -> [Balance]? {
        var enrichedBalances: [Balance]?

        if await cacheManager.hasValidCache {
            enrichedBalances = await cacheManager.getCachedBalances()
        }

        do {
            let (balancesResult, currenciesResult) = try await AsyncRetryHelper.withRetryOnce(delayNanoseconds: 400_000_000) {
                async let b = api.getBalances()
                async let c = api.getCurrencies()
                return try await (b, c)
            }
            let freshBalances = buildEnrichedBalances(
                balances: balancesResult.data,
                currencies: currenciesResult.data
            )
            await cacheManager.cacheBalances(freshBalances)
            await cacheManager.cacheCurrencies(currenciesResult.data)
            enrichedBalances = freshBalances
        } catch {
            // Keep cached balances if available
        }

        return enrichedBalances
    }
    
    func loadHolds(forceRefresh: Bool = false) async -> (holds: [UexHoldItem], totalAmount: Decimal?, totalAmountUsd: Decimal?)? {
        if !forceRefresh, await cacheManager.hasValidHoldsCache() {
            return await cacheManager.getCachedHolds()
        }

        do {
            let holdsResult = try await AsyncRetryHelper.withRetryOnce(delayNanoseconds: 400_000_000) { try await api.getUexHolds() }
            let holds = holdsResult.data.holds ?? []
            let totalAmount = holdsResult.data.totalAmount?.value
            let totalAmountUsd = holdsResult.data.totalAmountUsd?.value
            await cacheManager.cacheHolds(
                holds: holds,
                totalAmount: totalAmount,
                totalAmountUsd: totalAmountUsd
            )
            return (holds, totalAmount, totalAmountUsd)
        } catch {
            return await cacheManager.getCachedHolds()
        }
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
                chainShortName: currency.chain?.shortName,
                hasDestinationTag: currency.hasDestinationTag
            )
            
            let enrichedBalance = Balance(
                id: balanceResponse.currencyId,
                balance: balanceResponse.balance,
                balanceUsd: balanceResponse.balanceUsd,
                sort: balanceResponse.sort,
                currency: enrichedCurrency,
                address: balanceResponse.address,
                hash: balanceResponse.hash
            )
            enriched.append(enrichedBalance)
        }
        
        return enriched
    }
}

