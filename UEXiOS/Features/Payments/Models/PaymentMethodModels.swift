//
//  PaymentMethodModels.swift
//  UEXiOS
//
//  Created by Maks Paidych on 23.01.2026.
//

import Foundation

enum CashPaymentMethodType: String, CaseIterable, Identifiable {
    case paypal = "PayPal"
    case zelle = "Zelle"
    case wise = "Wise"
    case bank = "Bank"
    case card = "Card"
    case wire = "Wire Transfer"
    
    var id: String { rawValue }
}

struct CashPaymentMethod: Identifiable, Equatable {
    let id: Int
    let type: CashPaymentMethodType
    let title: String
    let subtitle: String?
    let detail: String?
    
    init(id: Int = Int.random(in: 1...1_000_000), type: CashPaymentMethodType, title: String, subtitle: String? = nil, detail: String? = nil) {
        self.id = id
        self.type = type
        self.title = title
        self.subtitle = subtitle
        self.detail = detail
    }
}

struct CurrencyOption: Identifiable, Equatable {
    let id: UUID
    let code: String
    let name: String
    var currencyId: Int?
    var logo: String?

    init(id: UUID = UUID(), code: String, name: String, currencyId: Int? = nil, logo: String? = nil) {
        self.id = id
        self.code = code
        self.name = name
        self.currencyId = currencyId
        self.logo = logo
    }
}

struct CountryOption: Identifiable, Equatable {
    let id: UUID
    let name: String
    let countryId: Int?
    
    init(id: UUID = UUID(), name: String, countryId: Int? = nil) {
        self.id = id
        self.name = name
        self.countryId = countryId
    }
}

