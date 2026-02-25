//
//  TransactionDetails.swift
//  UEXiOS
//
//  Created by Maks Paidych on 02.12.2025.
//

import SwiftUI

struct TransactionFeeOtherCurrency: Codable {
    let id: Int?
    let code: String
    let amount: String
}

/// Fee entry from transaction details API (e.g. exchange fee in UEXC when total_fee is 0 in main currency).
struct TransactionFeeItem: Codable {
    let amount: String
    let currencyId: Int
    let type: String?
    let percent: String?
}

struct TransactionDetails: Codable {
    let id: Int
    let endUserId: Int?
    let currencyId: Int
    let paymentMethod: PaymentMethod
    let merchantId: Int?
    let referenceId: Int?
    let uuid: String
    let transactionType: TransactionType
    let amount: String
    let totalFee: String
    /// When fee was paid in another currency (e.g. UEXC), API may send fee amount and code here.
    let feeOtherCurrency: [TransactionFeeOtherCurrency]?
    /// Alternative: API may send fees array with amount and currency_id (e.g. exchange fee in UEXC).
    let fees: [TransactionFeeItem]?
    let chargePercentage: String
    let chargeFixed: String
    let total: String
    let note: String?
    let status: String
    let createdAt: String
    let updatedAt: String
    let detail: DetailWrapper
    let userEnd: UserEnd?
    let currency: Currency
    
    // Using automatic key decoding from APIManager's keyDecodingStrategy = .convertFromSnakeCase
    // No custom CodingKeys needed - Swift will automatically convert snake_case to camelCase
    
    var statusColor: Color {
        switch status.lowercased() {
        case "pending":
            return .primaryBlue
        case "success":
            return .primaryGreen
        case "failed", "canceled":
            return .primaryRed
        default:
            return .gray
        }
    }
    
    var formattedDate: String {
        updatedAt.formattedDateFromUTC()
    }
}

struct DetailWrapper: Codable {
    let detail: String?
    
    enum CodingKeys: String, CodingKey {
        case detail
    }
    
    init(detail: String?) {
        self.detail = detail
    }
    
    init(from decoder: Decoder) throws {
        // Handle object like { "detail": "..." }
        if let keyed = try? decoder.container(keyedBy: CodingKeys.self) {
            self.detail = try keyed.decodeIfPresent(String.self, forKey: .detail)
            return
        }
        
        // Handle null, empty object {}, or string payload
        let container = try decoder.singleValueContainer()
        if container.decodeNil() {
            self.detail = nil
        } else if let dict = try? container.decode([String: String].self), dict.isEmpty {
            self.detail = nil
        } else {
            self.detail = try? container.decode(String.self)
        }
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        if let detail = detail {
            try container.encode(detail)
        } else {
            try container.encodeNil()
        }
    }
}

struct UserEnd: Codable {
    let id: Int
    let firstName: String
    let lastName: String
    let fullName: String
    let email: String
    
    // Using automatic key decoding from APIManager's keyDecodingStrategy = .convertFromSnakeCase
    // No custom CodingKeys needed - Swift will automatically convert snake_case to camelCase
}
