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
    /// Two path segments for send-crypto web view (e.g. "seg1/seg2"), optional for fiat/non-send balances.
    let hash: String?
}

struct Balance: Identifiable {
    let id: Int // currency_id (used as identifier)
    let balance: String
    let balanceUsd: String
    let sort: Int
    let currency: BalanceCurrency
    let address: String? // Wallet address if exists
    /// Two path segments for send-crypto web view (e.g. "seg1/seg2"), optional for fiat/non-send balances.
    let hash: String?

    /// Path for Send Crypto WebView. Nil if hash is missing or empty.
    var sendCryptoWebPath: String? {
        guard let hash = hash, !hash.isEmpty else { return nil }
        return "token/send/tatumio/\(hash)"
    }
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
    let chainTitle: String? // Chain full title (e.g., "Tron", "Solana")
    let chainShortName: String? // Chain short name (e.g., "TRX", "SOL")
    /// When true, Send Crypto form must show and require destination_tag (e.g. memo).
    let hasDestinationTag: Bool?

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
        case hasDestinationTag = "has_destination_tag"
    }

    init(id: Int, name: String, code: String, symbol: String, decimal: Int, logo: String, type: String?, isBase: Bool?, network: String, chainIcon: String?, chainTitle: String? = nil, chainShortName: String? = nil, hasDestinationTag: Bool? = nil) {
        self.id = id
        self.name = name
        self.code = code
        self.symbol = symbol
        self.decimal = decimal
        self.logo = logo
        self.type = type
        self.isBase = isBase
        self.network = network
        self.chainIcon = chainIcon
        self.chainTitle = chainTitle
        self.chainShortName = chainShortName
        self.hasDestinationTag = hasDestinationTag
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(Int.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        code = try container.decode(String.self, forKey: .code)
        symbol = try container.decode(String.self, forKey: .symbol)
        decimal = try container.decode(Int.self, forKey: .decimal)
        logo = try container.decode(String.self, forKey: .logo)
        type = try container.decodeIfPresent(String.self, forKey: .type)
        isBase = try container.decodeIfPresent(Bool.self, forKey: .isBase)
        network = try container.decode(String.self, forKey: .network)
        chainIcon = try container.decodeIfPresent(String.self, forKey: .chainIcon)
        chainTitle = nil
        chainShortName = nil
        hasDestinationTag = try container.decodeIfPresent(Bool.self, forKey: .hasDestinationTag)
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
    let hasDestinationTag: Bool?

    init(id: Int, name: String, code: String, symbol: String, decimal: Int, logo: String, type: String?, isBase: Bool?, network: String, chain: Chain?, hasDestinationTag: Bool? = nil) {
        self.id = id
        self.name = name
        self.code = code
        self.symbol = symbol
        self.decimal = decimal
        self.logo = logo
        self.type = type
        self.isBase = isBase
        self.network = network
        self.chain = chain
        self.hasDestinationTag = hasDestinationTag
    }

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
    let userId: Int? // Optional since it may not always be present
    
    enum CodingKeys: String, CodingKey {
        case currencyId = "currency_id"
        case address
        case userId = "user_id"
    }
}

