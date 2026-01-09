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
    
    enum CodingKeys: String, CodingKey {
        case statuses
        case paymentMethods = "payment_methods"
        case type
        // The API returns transaction type images where key is transaction_type.id
        // We'll try to decode from various possible keys
        case transactionTypeImages = "transaction_type_images"
    }
    
    // Memberwise initializer
    init(
        statuses: [String: String]? = nil,
        paymentMethods: [String: String]? = nil,
        type: [String: String]? = nil,
        transactionTypeImages: [String: String]? = nil
    ) {
        self.statuses = statuses
        self.paymentMethods = paymentMethods
        self.type = type
        self.transactionTypeImages = transactionTypeImages
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        statuses = try container.decodeIfPresent([String: String].self, forKey: .statuses)
        paymentMethods = try container.decodeIfPresent([String: String].self, forKey: .paymentMethods)
        type = try container.decodeIfPresent([String: String].self, forKey: .type)
        
        // Try to decode transaction_type_images first
        if let images = try? container.decodeIfPresent([String: String].self, forKey: .transactionTypeImages) {
            transactionTypeImages = images
        } else {
            // According to user: "ключ це transaction_type id, значення картинка в svg форматі"
            // The API returns transaction type images where key is transaction_type.id (as string)
            // The response structure might have transaction type images directly in the root
            // Try dynamic decoding - check all keys that might contain SVG images
            var imagesDict: [String: String] = [:]
            
            // Get all keys from the container
            let allKeys = container.allKeys
            for key in allKeys {
                // Skip known keys
                if key.stringValue == "statuses" || 
                   key.stringValue == "payment_methods" || 
                   key.stringValue == "type" ||
                   key.stringValue == "transaction_type_images" {
                    continue
                }
                
                // Try to decode as string - it might be SVG
                if let stringValue = try? container.decode(String.self, forKey: key) {
                    // Check if the value looks like SVG (contains <svg tag, or is a URL, or ends with .svg)
                    if stringValue.contains("<svg") || 
                       stringValue.hasPrefix("http://") || 
                       stringValue.hasPrefix("https://") || 
                       stringValue.hasSuffix(".svg") {
                        imagesDict[key.stringValue] = stringValue
                    }
                }
            }
            
            transactionTypeImages = imagesDict.isEmpty ? nil : imagesDict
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

