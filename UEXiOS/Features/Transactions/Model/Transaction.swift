//
//  Transaction.swift
//  UEXiOS
//
//  Created by Maks Paidych on 02.12.2025.
//

import Foundation
import SwiftUI
import UIKit

//MARK: Transaction Model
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
        return currency.code + " " + amount.formattedDecimal(precision: currency.decimal)
    }
    
    var displayTotalWithSign: String {
        let totalValue = total
        let sign = totalValue.hasPrefix("-") ? "-" : "+"
        let absoluteValue = totalValue.hasPrefix("-") ? String(totalValue.dropFirst()) : totalValue
        return currency.code + " " + sign + absoluteValue.formattedDecimal(precision: currency.decimal)
    }
    
    var formattedDate: String {
        updatedAt.formattedDateFromUTC()
    }
    
    var statusColor: Color {
        switch status.lowercased() {
        case "success":
            return .primaryGreen
        case "pending":
            return .primaryBlue
        case "failed", "cancelled":
            return .primaryRed
        case "active":
            return .primaryYellow
        default:
            return .gray
        }
    }
}

//MARK: PaymentMethod Model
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

//MARK: TransactionType Model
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
    
    // Helper to get SVG image URL/data from metadata
    func getSVGImage(metadata: TransactionMetadata?) -> String? {
        guard let metadata = metadata,
              let images = metadata.transactionTypeImages else {
            return nil
        }
        // Use type ID as string key
        return images[String(type)]
    }
    
    // Helper to get fallback image from Assets based on transaction type label
    @ViewBuilder
    func getFallbackImage() -> some View {
        let lowercasedLabel = label.lowercased()
        
        // Map transaction type labels to Asset image names
        let imageName: String? = {
            if lowercasedLabel.contains("exchange") && (lowercasedLabel.contains("to") || lowercasedLabel.contains("from")) {
                return "exchange_ic"
            } else if lowercasedLabel.contains("exchange") {
                return "exchange_arrows_ic"
            } else if lowercasedLabel.contains("deposit") {
                return "deposit_cash_ic"
            } else if lowercasedLabel.contains("withdrawal") || lowercasedLabel.contains("withdraw") {
                return "withdraw_dashboard_ic"
            } else if lowercasedLabel.contains("transferred") || lowercasedLabel.contains("transfer") {
                return "Transferred"
            } else if lowercasedLabel.contains("sent") || lowercasedLabel.contains("crypto sent") {
                return "send_crypto_ic"
            } else if lowercasedLabel.contains("received") || lowercasedLabel.contains("receive") {
                return "receive_crypto_ic"
            } else if lowercasedLabel.contains("sell") {
                return "Crypto sell"
            } else if lowercasedLabel.contains("buy") {
                return "exchange_ic"
            } else if lowercasedLabel.contains("investment") {
                return "bx-coin-stack"
            } else {
                return nil
            }
        }()
        
        // Use UIImage to load from Assets, then convert to SwiftUI Image
        if let imageName = imageName, let uiImage = UIImage(named: imageName) {
            Image(uiImage: uiImage)
                .resizable()
                .renderingMode(.template)
                .foregroundStyle(.white)
                .padding(7)
        } else {
            // Default placeholder if image not found or type not matched
            ZStack {
                Circle()
                    .fill(Color.white.opacity(0.1))
                Circle()
                    .stroke(Color.white.opacity(0.3), lineWidth: 1)
            }
        }
    }
}


//MARK: Currency Model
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

//MARK: TransactionItemMetadata Model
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


//MARK: ExchangePair Model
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
