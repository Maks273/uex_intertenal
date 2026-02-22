//
//  DepositModels.swift
//  UEXiOS
//

import Foundation

// MARK: - GET /api/v3/deposit/init

struct DepositInitResponse: Decodable {
    let status: Bool?
    let data: DepositInitData?
}

struct DepositInitData: Decodable {
    let defaultWallet: Int?
    let activeCurrencyList: [DepositCurrencyItem]?

    enum CodingKeys: String, CodingKey {
        case defaultWallet = "defaultWallet"
        case activeCurrencyList = "activeCurrencyList"
    }
}

struct DepositCurrencyItem: Decodable, Identifiable {
    let id: Int
    let code: String
    let type: String?
}

// MARK: - POST /api/v3/deposit/payment-methods

struct DepositPaymentMethodsRequest: Encodable {
    let currencyId: Int
    enum CodingKeys: String, CodingKey { case currencyId = "currency_id" }
}

struct DepositPaymentMethodsResponse: Decodable {
    let status: Bool?
    let data: DepositPaymentMethodsData?
}

struct DepositPaymentMethodsData: Decodable {
    let paymentMethods: [String: DepositPaymentMethodItem]?
    let preference: String?

    enum CodingKeys: String, CodingKey {
        case paymentMethods = "paymentMethods"
        case preference
    }
}

struct DepositPaymentMethodItem: Decodable, Identifiable {
    let id: Int
    let name: String
    let alias: String?
}

// MARK: - GET /api/v3/deposit/wire-transfer-types

struct DepositWireTransferTypesResponse: Decodable {
    let status: Bool?
    let data: DepositWireTransferTypesData?
}

struct DepositWireTransferTypesData: Decodable {
    let wireTransferTypes: [String]?

    enum CodingKeys: String, CodingKey {
        case wireTransferTypes = "wire_transfer_types"
    }
}

// MARK: - POST /api/v3/deposit/fees-limit

struct DepositFeesLimitRequest: Encodable {
    let currencyId: Int
    let paymentMethodId: Int
    let amount: String

    enum CodingKeys: String, CodingKey {
        case currencyId = "currency_id"
        case paymentMethodId = "payment_method_id"
        case amount
    }
}

struct DepositFeesLimitResponse: Decodable {
    let status: Bool?
    let data: DepositFeesLimitData?
}

struct DepositFeesLimitData: Decodable {
    let feesFixed: String?
    let feesPercentage: String?
    let totalFees: Double?
    let amount: String?
    let totalAmount: Double?
    let formattedFeesFixed: String?
    let formattedFeesPercentage: String?
    let formattedTotalFees: String?
    let formattedAmount: String?
    let formattedTotalAmount: String?
    let currencyId: Int?
    let currencyType: String?
    let currencyCode: String?
    let currencySymbol: String?
    let paymentMethodName: String?
    let min: String?
    let max: String?
}

// MARK: - POST /api/v3/deposit/confirm-url

struct DepositConfirmUrlRequest: Encodable {
    let currencyId: Int
    let paymentMethod: Int
    let amount: String
    var wireTransferType: String?

    enum CodingKeys: String, CodingKey {
        case currencyId = "currency_id"
        case paymentMethod = "payment_method"
        case amount
        case wireTransferType = "wire_transfer_type"
    }
}

struct DepositConfirmUrlResponse: Decodable {
    let status: Bool?
    let data: DepositConfirmUrlData?
}

struct DepositConfirmUrlData: Decodable {
    /// API returns snake_case "confirm_url"; decoder uses convertFromSnakeCase → confirmUrl
    let confirmUrl: String?
}
