//
//  CryptoWithdrawalModels.swift
//  UEXiOS
//

import Foundation

// MARK: - Available Balance (GET /api/withdrawal/crypto/available-balance?currency_id=)

struct CryptoAvailableBalanceResponse: Decodable {
    let status: Bool?
    let data: CryptoAvailableBalanceData?
}

struct CryptoAvailableBalanceData: Decodable {
    let amount: Decimal

    init(amount: Decimal) {
        self.amount = amount
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        if let d = try? container.decode(Double.self, forKey: .amount) {
            amount = Decimal(d)
        } else if let s = try? container.decode(String.self, forKey: .amount), let d = Decimal(string: s) {
            amount = d
        } else {
            amount = 0
        }
    }

    private enum CodingKeys: String, CodingKey { case amount }
}

// MARK: - Check Limit (POST /api/withdrawal/crypto/check-limit)

struct CheckCryptoWithdrawalLimitRequest: Encodable {
    let currencyId: Int
    let amount: String
    let recipient: String
    let destinationTag: String?
    let feeOtherCurrency: Bool?

    enum CodingKeys: String, CodingKey {
        case currencyId = "currency_id"
        case amount
        case recipient
        case destinationTag = "destination_tag"
        case feeOtherCurrency = "fee_other_currency"
    }
}

struct CheckCryptoWithdrawalLimitResponse: Decodable {
    let status: Bool?
    let data: CheckCryptoWithdrawalLimitData?
}

/// Min/max limits from check-limit response. When `max_limit` is null, use available balance as max.
struct CheckCryptoWithdrawalLimitMetadata: Decodable {
    let minLimit: String?
    let maxLimit: String?
}

struct CheckCryptoWithdrawalLimitData: Decodable {
    let amount: String?
    let grossAmount: String?
    let totalFee: String?
    let feeOtherCurrency: [CryptoWithdrawalFeeCurrency]?
    let metadata: CheckCryptoWithdrawalLimitMetadata?

    enum CodingKeys: String, CodingKey {
        case amount
        case grossAmount
        case totalFee
        case feeOtherCurrency
        case metadata
    }

    init(amount: String?, grossAmount: String?, totalFee: String?, feeOtherCurrency: [CryptoWithdrawalFeeCurrency]?, metadata: CheckCryptoWithdrawalLimitMetadata? = nil) {
        self.amount = amount
        self.grossAmount = grossAmount
        self.totalFee = totalFee
        self.feeOtherCurrency = feeOtherCurrency
        self.metadata = metadata
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        amount = Self.decodeString(from: container, forKey: .amount)
        grossAmount = Self.decodeString(from: container, forKey: .grossAmount)
        totalFee = Self.decodeString(from: container, forKey: .totalFee)
        feeOtherCurrency = try container.decodeIfPresent([CryptoWithdrawalFeeCurrency].self, forKey: .feeOtherCurrency)
        metadata = try container.decodeIfPresent(CheckCryptoWithdrawalLimitMetadata.self, forKey: .metadata)
    }

    private static func decodeString(from container: KeyedDecodingContainer<CodingKeys>, forKey key: CodingKeys) -> String? {
        if let s = try? container.decodeIfPresent(String.self, forKey: key) { return s }
        if let n = try? container.decodeIfPresent(Int.self, forKey: key) { return "\(n)" }
        if let n = try? container.decodeIfPresent(Double.self, forKey: key) { return "\(n)" }
        return nil
    }
}

struct CryptoWithdrawalFeeCurrency: Decodable, Identifiable {
    let id: Int
    let code: String
    let amount: String
}

// MARK: - Create (POST /api/withdrawal/crypto/create)
// code — код з пошти (email verification code)
// one_time_password — код з Google Authenticator (2FA)

struct CreateCryptoWithdrawalRequest: Encodable {
    let currencyId: Int
    let amount: String
    let recipient: String
    let destinationTag: String?
    /// true = pay fee in UEXC, false = pay fee in withdrawal currency (e.g. SOL).
    let feeOtherCurrency: Bool?
    /// Code from Google Authenticator (2FA).
    let oneTimePassword: String?
    /// Code from email (verification code sent to user's email).
    let code: String?

    enum CodingKeys: String, CodingKey {
        case currencyId = "currency_id"
        case amount
        case recipient
        case destinationTag = "destination_tag"
        case feeOtherCurrency = "fee_other_currency"
        case oneTimePassword = "one_time_password"
        case code
    }
}

struct CreateCryptoWithdrawalResponse: Decodable {
    let status: Bool?
    let data: CreateCryptoWithdrawalData?
}

struct CreateCryptoWithdrawalData: Decodable {
    let amount: String?
}
