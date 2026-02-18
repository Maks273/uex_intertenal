//
//  BalancesAPIManagerProtocol.swift
//  UEXiOS
//
//  Created by Maks Paidych on 09.01.2026.
//

import Foundation

protocol BalancesAPIManagerProtocol {
    func getBalances() async throws -> DataContainer<[BalanceResponse]>
    func getBalanceHistory(interval: String) async throws -> DataContainer<[BalanceHistoryPointResponse]>
    func getCurrencies() async throws -> DataContainer<[CurrencyDetail]>
    func getOrCreateWallet(currencyId: Int) async throws -> DataContainer<WalletResponse>
    func getCurrencyChangeByInterval(currencyId: Int, interval: String) async throws -> CurrencyChangeByIntervalResponse
    func getCoinmarketcapInfo(currencyId: Int) async throws -> CoinmarketcapInfoResponse
}

