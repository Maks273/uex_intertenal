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
    
    enum CodingKeys: String, CodingKey {
        case statuses
        case paymentMethods = "payment_methods"
        case type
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

