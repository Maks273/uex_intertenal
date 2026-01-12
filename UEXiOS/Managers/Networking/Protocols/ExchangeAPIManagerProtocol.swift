//
//  ExchangeAPIManagerProtocol.swift
//  UEXiOS
//
//  Created by Maks Paidych on 12.01.2026.
//

import Foundation

protocol ExchangeAPIManagerProtocol {
    func getExchangeCurrencies() async throws -> DataContainer<[ExchangeCurrency]>
    func getExchangeRate(request: ExchangeRateRequest) async throws -> DataContainer<ExchangeRateResponse>
    func createExchange(request: CreateExchangeRequest) async throws -> DataContainer<CreateExchangeResponse>
}

