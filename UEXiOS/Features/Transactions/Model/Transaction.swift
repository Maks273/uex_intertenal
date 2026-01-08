//
//  Transaction.swift
//  UEXiOS
//
//  Created by Maks Paidych on 02.12.2025.
//

import Foundation
import SwiftUI

struct Transaction: Codable, Identifiable {
    let id: Int
    let endUserId: Int?
    let paymentMethod: PaymentMethod
    let merchantId: Int?
    let uuid: String
    let transactionType: TransactionType
    let amount: String
    let chargePercentage: String
    let chargeFixed: String
    let total: String
    let totalFee: String?
    let status: String
    let createdAt: String
    let updatedAt: String
    let currency: Currency
    let confirmations: Int?
    let referenceId: Int?
    let note: String?
    let userEnd: UserEnd?
    let metadata: TransactionItemMetadata?
    
    // Using automatic key decoding from APIManager's keyDecodingStrategy = .convertFromSnakeCase
    // No custom CodingKeys needed - Swift will automatically convert snake_case to camelCase
    
    init(
        id: Int,
        endUserId: Int?,
        paymentMethod: PaymentMethod,
        merchantId: Int?,
        uuid: String,
        transactionType: TransactionType,
        amount: String,
        chargePercentage: String,
        chargeFixed: String,
        total: String,
        totalFee: String?,
        status: String,
        createdAt: String,
        updatedAt: String,
        currency: Currency,
        confirmations: Int?,
        referenceId: Int?,
        note: String?,
        userEnd: UserEnd?,
        metadata: TransactionItemMetadata?
    ) {
        self.id = id
        self.endUserId = endUserId
        self.paymentMethod = paymentMethod
        self.merchantId = merchantId
        self.uuid = uuid
        self.transactionType = transactionType
        self.amount = amount
        self.chargePercentage = chargePercentage
        self.chargeFixed = chargeFixed
        self.total = total
        self.totalFee = totalFee
        self.status = status
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.currency = currency
        self.confirmations = confirmations
        self.referenceId = referenceId
        self.note = note
        self.userEnd = userEnd
        self.metadata = metadata
    }
    
    init(from decoder: Decoder) throws {
        // Use automatic key decoding from APIManager's keyDecodingStrategy
        // Swift will automatically create CodingKeys based on property names
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(Int.self, forKey: .id)
        endUserId = try container.decodeIfPresent(Int.self, forKey: .endUserId)
        paymentMethod = try container.decode(PaymentMethod.self, forKey: .paymentMethod)
        merchantId = try container.decodeIfPresent(Int.self, forKey: .merchantId)
        uuid = try container.decode(String.self, forKey: .uuid)
        transactionType = try container.decode(TransactionType.self, forKey: .transactionType)
        amount = try container.decode(String.self, forKey: .amount)
        chargePercentage = try container.decode(String.self, forKey: .chargePercentage)
        chargeFixed = try container.decode(String.self, forKey: .chargeFixed)
        total = try container.decode(String.self, forKey: .total)
        totalFee = try container.decodeIfPresent(String.self, forKey: .totalFee)
        status = try container.decode(String.self, forKey: .status)
        createdAt = try container.decode(String.self, forKey: .createdAt)
        updatedAt = try container.decode(String.self, forKey: .updatedAt)
        currency = try container.decode(Currency.self, forKey: .currency)
        confirmations = try container.decodeIfPresent(Int.self, forKey: .confirmations)
        referenceId = try container.decodeIfPresent(Int.self, forKey: .referenceId)
        note = try container.decodeIfPresent(String.self, forKey: .note)
        userEnd = try container.decodeIfPresent(UserEnd.self, forKey: .userEnd)
        // Safely decode metadata - use try? to ensure it never throws
        metadata = try? container.decodeIfPresent(TransactionItemMetadata.self, forKey: .metadata)
    }
    
    // Computed property for backward compatibility
    var subtotal: String {
        return amount
    }
    
    var displayPrice: String {
        return currency.code + " " + amount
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
    
    var statusColor: Color {
        switch status.lowercased() {
        case "success":
            return .primaryGreen
        case "pending":
            return .primaryBlue
        case "failed", "canceled":
            return .primaryRed
        default:
            return .gray
        }
    }
}

struct PaymentMethod: Codable {
    let type: Int
    let label: String
    
    enum CodingKeys: String, CodingKey {
        case type
        case label
    }
    
    // Computed property for backward compatibility
    var name: String {
        return label
    }
}

struct TransactionType: Codable {
    let type: Int
    let label: String
    let description: String?
    
    enum CodingKeys: String, CodingKey {
        case type
        case label
        case description
    }
    
    // Computed property for backward compatibility
    var name: String {
        return label
    }
}

struct Currency: Codable {
    let name: String
    let code: String
    let symbol: String
    let decimal: Int
    let logo: String
    
    var logoUrl: URL? {
        ImageManager.shared.imageUrl(for: logo)
    }
}

// Transaction metadata can be either an object with exchange_pair or an empty array
struct TransactionItemMetadata: Codable {
    let exchangePair: ExchangePair?
    
    enum CodingKeys: String, CodingKey {
        case exchangePair = "exchange_pair"
    }
    
    init(exchangePair: ExchangePair?) {
        self.exchangePair = exchangePair
    }
    
    init(from decoder: Decoder) throws {
        // Never throw an error - always succeed, even if decoding fails
        // Try to decode as a keyed container first (object with exchange_pair)
        if let container = try? decoder.container(keyedBy: CodingKeys.self) {
            self.exchangePair = try? container.decodeIfPresent(ExchangePair.self, forKey: .exchangePair)
            return
        }
        
        // Try to decode as a single value container (empty array or null)
        guard let container = try? decoder.singleValueContainer() else {
            self.exchangePair = nil
            return
        }
        
        // Handle null
        if (try? container.decodeNil()) == true {
            self.exchangePair = nil
            return
        }
        
        // Try to decode as empty array - we don't care about the type, just that it's an array
        // Try different array types
        if (try? container.decode([String].self)) != nil {
            self.exchangePair = nil
            return
        }
        
        if (try? container.decode([Int].self)) != nil {
            self.exchangePair = nil
            return
        }
        
        // Try to decode as array of AnyCodable
        if (try? container.decode([AnyCodable].self)) != nil {
            self.exchangePair = nil
            return
        }
        
        // If all decoding fails, set to nil
        self.exchangePair = nil
    }
    
    func encode(to encoder: Encoder) throws {
        if let exchangePair = exchangePair {
            var container = encoder.container(keyedBy: CodingKeys.self)
            try container.encode(exchangePair, forKey: .exchangePair)
        } else {
            var container = encoder.singleValueContainer()
            try container.encode([String]())
        }
    }
}

// Helper to decode arrays of unknown type
private struct AnyCodable: Codable {
    init(from decoder: Decoder) throws {
        // Accept any value - just skip it
        _ = try? decoder.singleValueContainer().decodeNil()
    }
    
    func encode(to encoder: Encoder) throws {
        // Encode nothing
    }
}

struct ExchangePair: Codable {
    let createdAt: String?
    let toTransactionId: Int?
    let currencies: [String]?
    let pairId: String?
    let exchangeType: String?
    let fromTransactionId: Int?
    
    enum CodingKeys: String, CodingKey {
        case createdAt = "created_at"
        case toTransactionId = "to_transaction_id"
        case currencies
        case pairId = "pair_id"
        case exchangeType = "exchange_type"
        case fromTransactionId = "from_transaction_id"
    }
}
