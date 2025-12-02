//
//  TransactionDetails.swift
//  UEXiOS
//
//  Created by Maks Paidych on 02.12.2025.
//

import SwiftUI

struct TransactionDetails: Codable {
    let id: Int
    let endUserId: Int
    let currencyId: Int
    let paymentMethod: PaymentMethod
    let merchantId: Int?
    let referenceId: Int?
    let uuid: String
    let transactionType: TransactionType
    let amount: String
    let totalFee: String
    let chargePercentage: String
    let chargeFixed: String
    let total: String
    let note: String?
    let status: String
    let createdAt: String
    let updatedAt: String
    let detail: DetailWrapper
    let userEnd: UserEnd
    let currency: Currency
    
    enum CodingKeys: String, CodingKey {
        case id
        case endUserId = "end_user_id"
        case currencyId = "currency_id"
        case paymentMethod = "payment_method"
        case merchantId = "merchant_id"
        case referenceId = "reference_id"
        case uuid
        case transactionType = "transaction_type"
        case amount
        case totalFee = "total_fee"
        case chargePercentage = "charge_percentage"
        case chargeFixed = "charge_fixed"
        case total
        case note
        case status
        case createdAt = "created_at"
        case updatedAt = "updated_at"
        case detail
        case userEnd = "user_end"
        case currency
    }
    
    var statusColor: Color {
        switch status.lowercased() {
        case "pending":
            return .primaryBlue
        case "success":
            return .primaryGreen
        case "failed":
            return .primaryRed
        default:
            return .gray
        }
    }
}

struct DetailWrapper: Codable {
    let detail: String?
}

struct UserEnd: Codable {
    let id: Int
    let firstName: String
    let lastName: String
    let fullName: String
    let email: String
    
    enum CodingKeys: String, CodingKey {
        case id
        case firstName = "first_name"
        case lastName = "last_name"
        case fullName = "full_name"
        case email
    }
}
