//
//  Transaction.swift
//  UEXiOS
//
//  Created by Maks Paidych on 02.12.2025.
//

import Foundation

struct Transaction: Codable, Identifiable {
    let id: Int
    let endUserId: Int
    let paymentMethod: PaymentMethod
    let merchantId: Int
    let uuid: String
    let transactionType: TransactionType
    let subtotal: String
    let percentage: String
    let chargePercentage: String
    let chargeFixed: String
    let total: String
    let status: String
    let createdAt: String
    let updatedAt: String
    let currency: Currency
    
    enum CodingKeys: String, CodingKey {
        case id
        case endUserId = "end_user_id"
        case paymentMethod = "payment_method"
        case merchantId = "merchant_id"
        case uuid
        case transactionType = "transaction_type"
        case subtotal
        case percentage
        case chargePercentage = "charge_percentage"
        case chargeFixed = "charge_fixed"
        case total
        case status
        case createdAt = "created_at"
        case updatedAt = "updated_at"
        case currency
    }
    
    var displayPrice: String {
        return currency.code + " " + subtotal
    }
}

struct PaymentMethod: Codable {
    let type: Int
    let name: String
}

struct TransactionType: Codable {
    let type: Int
    let name: String
}

struct Currency: Codable {
    let name: String
    let code: String
    let symbol: String
    let decimal: Int
    let logo: String
}
