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
    let oneTimePassword: String? = "123456"
    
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

// MARK: - Parent Currency Detail (simplified, no recursion)
struct ParentCurrencyDetail: Codable {
    let id: Int
    let code: String
    let name: String
    let symbol: String
    let logo: String
    let decimal: Int
    let network: String
    let type: String?
    let isBase: Bool?
    let status: Bool?
    let chain: ExchangeChain?
    let hasDestinationTag: Bool?
}

// MARK: - Exchange Currency Detail (for create exchange response)
struct ExchangeCurrencyDetail: Codable {
    let id: Int
    let code: String
    let name: String
    let symbol: String
    let logo: String
    let decimal: Int
    let network: String
    let type: String?
    let isBase: Bool?
    let status: Bool?
    let parent: ParentCurrencyDetail?
    let chain: ExchangeChain?
    let hasDestinationTag: Bool?
    
    enum CodingKeys: String, CodingKey {
        case id
        case code
        case name
        case symbol
        case logo
        case decimal
        case network
        case type
        case isBase
        case status
        case parent
        case chain
        case hasDestinationTag
    }
    
    init(
        id: Int,
        code: String,
        name: String,
        symbol: String,
        logo: String,
        decimal: Int,
        network: String,
        type: String? = nil,
        isBase: Bool? = nil,
        status: Bool? = nil,
        parent: ParentCurrencyDetail? = nil,
        chain: ExchangeChain? = nil,
        hasDestinationTag: Bool? = nil
    ) {
        self.id = id
        self.code = code
        self.name = name
        self.symbol = symbol
        self.logo = logo
        self.decimal = decimal
        self.network = network
        self.type = type
        self.isBase = isBase
        self.status = status
        self.parent = parent
        self.chain = chain
        self.hasDestinationTag = hasDestinationTag
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(Int.self, forKey: .id)
        code = try container.decode(String.self, forKey: .code)
        name = try container.decode(String.self, forKey: .name)
        symbol = try container.decode(String.self, forKey: .symbol)
        logo = try container.decode(String.self, forKey: .logo)
        decimal = try container.decode(Int.self, forKey: .decimal)
        network = try container.decode(String.self, forKey: .network)
        type = try container.decodeIfPresent(String.self, forKey: .type)
        isBase = try container.decodeIfPresent(Bool.self, forKey: .isBase)
        status = try container.decodeIfPresent(Bool.self, forKey: .status)
        
        // Handle parent: can be null or an object
        if container.contains(.parent) {
            if try container.decodeNil(forKey: .parent) {
                parent = nil
            } else {
                parent = try container.decodeIfPresent(ParentCurrencyDetail.self, forKey: .parent)
            }
        } else {
            parent = nil
        }
        
        chain = try container.decodeIfPresent(ExchangeChain.self, forKey: .chain)
        hasDestinationTag = try container.decodeIfPresent(Bool.self, forKey: .hasDestinationTag)
    }
}

// MARK: - Exchange Chain
struct ExchangeChain: Codable {
    let id: Int
    let groupId: Int
    let title: String
    let shortName: String
    let fullName: String
    let icon: String
    let metadata: [String]
}

// MARK: - Create Exchange Response
struct CreateExchangeResponse: Codable {
    let convert: String
    let currencyFrom: ExchangeCurrencyDetail
    let currencyTo: ExchangeCurrencyDetail
    let newBalance: String?
    let id: Int?
    let transactionId: Int?
    let pdfUrl: String?
    
    enum CodingKeys: String, CodingKey {
        case convert
        case currencyFrom
        case currencyTo
        case newBalance
        case id
        case transactionId = "transaction_id"
        case pdfUrl = "pdf_url"
        case transaction
    }
    
    enum TransactionKeys: String, CodingKey {
        case id
        case transactionId = "transaction_id"
        case pdfUrl = "pdf_url"
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        convert = try container.decode(String.self, forKey: .convert)
        currencyFrom = try container.decode(ExchangeCurrencyDetail.self, forKey: .currencyFrom)
        currencyTo = try container.decode(ExchangeCurrencyDetail.self, forKey: .currencyTo)
        newBalance = try container.decodeIfPresent(String.self, forKey: .newBalance)
        var idValue = Self.decodeOptionalInt(from: container, forKey: .id)
        var transactionIdValue = Self.decodeOptionalInt(from: container, forKey: .transactionId)
        var pdfUrlValue = try container.decodeIfPresent(String.self, forKey: .pdfUrl)
        
        if container.contains(.transaction) {
            let transactionContainer = try container.nestedContainer(keyedBy: TransactionKeys.self, forKey: .transaction)
            let nestedId = Self.decodeOptionalInt(from: transactionContainer, forKey: .id)
            let nestedTransactionId = Self.decodeOptionalInt(from: transactionContainer, forKey: .transactionId)
            let nestedPdfUrl = try transactionContainer.decodeIfPresent(String.self, forKey: .pdfUrl)
            
            if idValue == nil { idValue = nestedId }
            if transactionIdValue == nil { transactionIdValue = nestedTransactionId }
            if pdfUrlValue == nil || pdfUrlValue?.isEmpty == true { pdfUrlValue = nestedPdfUrl }
        }
        
        id = idValue
        transactionId = transactionIdValue
        pdfUrl = pdfUrlValue
    }

    init(
        convert: String,
        currencyFrom: ExchangeCurrencyDetail,
        currencyTo: ExchangeCurrencyDetail,
        newBalance: String?,
        id: Int?,
        transactionId: Int?,
        pdfUrl: String?
    ) {
        self.convert = convert
        self.currencyFrom = currencyFrom
        self.currencyTo = currencyTo
        self.newBalance = newBalance
        self.id = id
        self.transactionId = transactionId
        self.pdfUrl = pdfUrl
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(convert, forKey: .convert)
        try container.encode(currencyFrom, forKey: .currencyFrom)
        try container.encode(currencyTo, forKey: .currencyTo)
        try container.encodeIfPresent(newBalance, forKey: .newBalance)
        try container.encodeIfPresent(id, forKey: .id)
        try container.encodeIfPresent(transactionId, forKey: .transactionId)
        try container.encodeIfPresent(pdfUrl, forKey: .pdfUrl)
    }
    
    private static func decodeOptionalInt<K: CodingKey>(
        from container: KeyedDecodingContainer<K>,
        forKey key: K
    ) -> Int? {
        if let value = try? container.decodeIfPresent(Int.self, forKey: key) {
            return value
        }
        if let stringValue = try? container.decodeIfPresent(String.self, forKey: key),
           let intValue = Int(stringValue) {
            return intValue
        }
        return nil
    }
}

