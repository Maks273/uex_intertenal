//
//  ExchangeModels.swift
//  UEXiOS
//
//  Created by Maks Paidych on 09.01.2026.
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
    
    enum CodingKeys: String, CodingKey {
        case id
        case code
        case name
        case symbol
        case logo
        case decimal
        case balance
        case balanceUsd = "balance_usd"
    }
    
    init(id: Int, code: String, name: String, symbol: String, logo: String, decimal: Int, balance: String?, balanceUsd: String?) {
        self.id = id
        self.code = code
        self.name = name
        self.symbol = symbol
        self.logo = logo
        self.decimal = decimal
        self.balance = balance
        self.balanceUsd = balanceUsd
    }
    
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

// MARK: - Exchange Fee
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
    let feeOtherCurrency: Bool?
    let oneTimePassword: String?
    
    enum CodingKeys: String, CodingKey {
        case from
        case to
        case amount
        case feeOtherCurrency = "fee_other_currency"
        case oneTimePassword = "one_time_password"
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(from, forKey: .from)
        try container.encode(to, forKey: .to)
        try container.encode(amount, forKey: .amount)
        
        // Encode feeOtherCurrency: true if true, null if false, omit if nil
        if let feeOtherCurrency = feeOtherCurrency {
            if feeOtherCurrency {
                try container.encode(true, forKey: .feeOtherCurrency)
            } else {
                // Encode as null when false - some APIs expect null instead of omitting
                try container.encodeNil(forKey: .feeOtherCurrency)
            }
        }
        
        // Only encode oneTimePassword if it's not nil
        if let oneTimePassword = oneTimePassword {
            try container.encode(oneTimePassword, forKey: .oneTimePassword)
        }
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

