//
//  Balance.swift
//  UEXiOS
//
//  Created by Maks Paidych on 09.01.2026.
//

import Foundation

struct BalanceResponse: Codable {
    let id: Int // Balance ID (not currency_id)
    let currencyId: Int // currency_id from API (auto-converted from snake_case)
    let balance: String
    let balanceUsd: String // balance_usd from API (auto-converted)
    let sort: Int
    let address: String? // Wallet address if exists
}

struct Balance: Identifiable {
    let id: Int // currency_id (used as identifier)
    let balance: String
    let balanceUsd: String
    let sort: Int
    let currency: BalanceCurrency
    let address: String? // Wallet address if exists
}

struct BalanceCurrency: Codable {
    let id: Int
    let name: String
    let code: String
    let symbol: String
    let decimal: Int
    let logo: String
    let type: String? // "fiat" or "crypto"
    let isBase: Bool? // true if this is the base currency for the code
    let network: String // Network name (e.g., "BTC", "ETH", "TRX")
    let chainIcon: String? // Chain icon for network display
    
    enum CodingKeys: String, CodingKey {
        case id
        case name
        case code
        case symbol
        case decimal
        case logo
        case type
        case isBase = "is_base"
        case network
        case chainIcon
    }
    
    var logoUrl: URL? {
        ImageManager.shared.imageUrl(for: logo)
    }
    
    var chainIconUrl: URL? {
        guard let chainIcon = chainIcon else { return nil }
        return ImageManager.shared.imageUrl(for: chainIcon)
    }
}


struct Chain: Codable {
    let groupId: Int
    let id: Int
    let title: String
    let shortName: String
    let fullName: String
    let metadata: [String] // Array of strings, can be empty
    let icon: String
}


struct CurrencyDetail: Codable, Identifiable {
    let id: Int
    let name: String
    let code: String
    let symbol: String
    let decimal: Int
    let logo: String
    let type: String? // "fiat" or "crypto"
    let isBase: Bool? // true if this is the base currency for the code (auto-converted from is_base by JSONDecoder)
    let network: String // Network name (e.g., "BTC", "ETH", "TRX")
    let chain: Chain? // Chain information with icon
    
    var logoUrl: URL? {
        ImageManager.shared.imageUrl(for: logo)
    }
    
    var chainIconUrl: URL? {
        guard let chainIcon = chain?.icon else { return nil }
        return ImageManager.shared.imageUrl(for: chainIcon)
    }
}

struct WalletResponse: Codable {
    let currencyId: Int
    let address: String
    
    enum CodingKeys: String, CodingKey {
        case currencyId = "currency_id"
        case address
    }
}

