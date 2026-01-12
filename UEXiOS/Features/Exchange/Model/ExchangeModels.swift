//
//  ExchangeModels.swift
//  UEXiOS
//
//  Created by Maks Paidych on 12.01.2026.
//

import Foundation

// MARK: - Exchange Currency Response
struct ExchangeCurrency: Codable, Identifiable {
    let id: Int
    let code: String
    let name: String
    let symbol: String
    let logo: String
    let decimal: Int
    let balance: String?
    let balanceUsd: String?
    
    var logoUrl: URL? {
        ImageManager.shared.imageUrl(for: logo)
    }
}

// MARK: - Exchange Rate Request
struct ExchangeRateRequest: Codable {
    let from: Int
    let to: Int
    let amount: String
    let feeOtherCurrency: Bool?
    
    enum CodingKeys: String, CodingKey {
        case from
        case to
        case amount
        case feeOtherCurrency = "fee_other_currency"
    }
}

// MARK: - Exchange Rate Response
struct ExchangeRateResponse: Codable {
    let rate: String
    let rateWithoutCommission: String?
    let convert: String
    let convertWithoutCommission: String?
    let commission: String
    let rateUsd: String?
    let dogLimit: Int?
    let fees: [ExchangeFee]?
    
    enum CodingKeys: String, CodingKey {
        case rate
        case rateWithoutCommission = "rate_without_commission"
        case convert
        case convertWithoutCommission = "convert_without_commission"
        case commission
        case rateUsd = "rate_usd"
        case dogLimit = "dog_limit"
        case fees
    }
}

struct ExchangeFee: Codable {
    let id: Int
    let code: String
    let amount: String
}

// MARK: - Create Exchange Request
struct CreateExchangeRequest: Codable {
    let from: Int
    let to: Int
    let amount: String
    let feeOtherCurrency: Bool
    let oneTimePassword: String?
    
    enum CodingKeys: String, CodingKey {
        case from
        case to
        case amount
        case feeOtherCurrency = "fee_other_currency"
        case oneTimePassword = "one_time_password"
    }
}

// MARK: - Create Exchange Response
struct CreateExchangeResponse: Codable {
    let id: Int
    let fromCurrency: ExchangeCurrency
    let toCurrency: ExchangeCurrency
    let amount: String
    let convertedAmount: String
    let rate: String
    let commission: String
    let status: String
    let createdAt: String
    
    enum CodingKeys: String, CodingKey {
        case id
        case fromCurrency = "from_currency"
        case toCurrency = "to_currency"
        case amount
        case convertedAmount = "converted_amount"
        case rate
        case commission
        case status
        case createdAt = "created_at"
    }
}

