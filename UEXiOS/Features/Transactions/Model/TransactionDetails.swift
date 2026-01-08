//
//  TransactionDetails.swift
//  UEXiOS
//
//  Created by Maks Paidych on 02.12.2025.
//

import SwiftUI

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
        // Date comes in format "2025-05-23 08:05:16", convert to "05/23/2025 08:05:16"
        let components = updatedAt.split(separator: " ")
        guard components.count == 2 else {
            return updatedAt
        }
        
        let datePart = String(components[0])
        let timePart = String(components[1])
        
        let dateComponents = datePart.split(separator: "-")
        guard dateComponents.count == 3,
              let year = Int(dateComponents[0]),
              let month = Int(dateComponents[1]),
              let day = Int(dateComponents[2]) else {
            return updatedAt
        }
        
        return String(format: "%02d/%02d/%04d %@", month, day, year, timePart)
    }
}

struct DetailWrapper: Codable {
    let detail: String?
    
    init(detail: String?) {
        self.detail = detail
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        // Handle both null and empty object {}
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
