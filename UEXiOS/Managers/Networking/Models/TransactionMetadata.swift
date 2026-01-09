//
//  TransactionMetadata.swift
//  UEXiOS
//
//  Created by Maks Paidych on 08.01.2026.
//

import Foundation

struct TransactionMetadata: Codable {
    let statuses: [String: String]?
    let paymentMethods: [String: String]?
    let type: [String: String]?
    // Transaction type images: key = transaction_type.id (as String), value = SVG image (as String - can be URL or inline SVG)
    let transactionTypeImages: [String: String]?
    // Payment method icons
    let paymentMethodIcons: [String: String]?
    
    enum CodingKeys: String, CodingKey {
        case statuses
        case paymentMethods = "payment_methods"
        case type
        case transactionTypeImages = "icons"
        case paymentMethodIcons = "payment_method_icons"
    }
    
    // Memberwise initializer
    init(
        statuses: [String: String]? = nil,
        paymentMethods: [String: String]? = nil,
        type: [String: String]? = nil,
        transactionTypeImages: [String: String]? = nil,
        paymentMethodIcons: [String: String]? = nil
    ) {
        self.statuses = statuses
        self.paymentMethods = paymentMethods
        self.type = type
        self.transactionTypeImages = transactionTypeImages
        self.paymentMethodIcons = paymentMethodIcons
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        statuses = try container.decodeIfPresent([String: String].self, forKey: .statuses)
        paymentMethods = try container.decodeIfPresent([String: String].self, forKey: .paymentMethods)
        type = try container.decodeIfPresent([String: String].self, forKey: .type)
        
        // Decode transaction type icons from "icons" field
        // Some values can be null, so we need to decode as [String: String?] and filter out nil values
        if let iconsDict = try? container.decodeIfPresent([String: String?].self, forKey: .transactionTypeImages) {
            transactionTypeImages = iconsDict.compactMapValues { $0 }
        } else {
            transactionTypeImages = nil
        }
        
        // Decode payment method icons (some values can be null)
        if let iconsDict = try? container.decodeIfPresent([String: String?].self, forKey: .paymentMethodIcons) {
            paymentMethodIcons = iconsDict.compactMapValues { $0 }
        } else {
            paymentMethodIcons = nil
        }
    }
    
    // Helper computed properties for easier access
    var statusesList: [(key: String, value: String)] {
        guard let statuses = statuses else { return [] }
        return statuses.map { (key: $0.key, value: $0.value) }
    }
    
    var paymentMethodsList: [(key: String, value: String)] {
        guard let paymentMethods = paymentMethods else { return [] }
        return paymentMethods.map { (key: $0.key, value: $0.value) }
    }
    
    var typesList: [(key: String, value: String)] {
        guard let type = type else { return [] }
        return type.map { (key: $0.key, value: $0.value) }
    }
}

