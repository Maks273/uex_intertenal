//
//  CoinmarketcapInfoResponse.swift
//  UEXiOS
//

import Foundation

struct CoinmarketcapInfoRequest: Encodable {
    let currencyId: Int
    enum CodingKeys: String, CodingKey {
        case currencyId = "currency_id"
    }
}

struct CoinmarketcapInfoResponse: Decodable {
    let data: CoinmarketcapInfoData?
}

/// API returns stats nested under "stats" and description in "text". We decode and flatten for the UI.
struct CoinmarketcapInfoData: Decodable {
    let text: String?
    let marketCap: String?
    let circulatingSupply: String?
    let totalSupply: String?
    let contractSecurity: String?
    let honeypotRisk: String?

    init(text: String? = nil, marketCap: String? = nil, circulatingSupply: String? = nil, totalSupply: String? = nil, contractSecurity: String? = nil, honeypotRisk: String? = nil) {
        self.text = text
        self.marketCap = marketCap
        self.circulatingSupply = circulatingSupply
        self.totalSupply = totalSupply
        self.contractSecurity = contractSecurity
        self.honeypotRisk = honeypotRisk
    }

    private enum RootCodingKeys: String, CodingKey {
        case text
        case symbol
        case contractSecurity
        case honeypotRisk
        case stats
    }

    private struct StatsPayload: Decodable {
        let supply: Double?
        let marketCap: Double?
        let totalSupply: Double?

        /// APIManager uses keyDecodingStrategy = .convertFromSnakeCase, so keys arrive as camelCase.
        enum CodingKeys: String, CodingKey {
            case supply
            case marketCap
            case totalSupply
        }

        init(from decoder: Decoder) throws {
            let c = try decoder.container(keyedBy: CodingKeys.self)
            supply = Self.decodeDouble(from: c, forKey: .supply)
            marketCap = Self.decodeDouble(from: c, forKey: .marketCap)
            totalSupply = Self.decodeDouble(from: c, forKey: .totalSupply)
        }

        private static func decodeDouble(from container: KeyedDecodingContainer<CodingKeys>, forKey key: CodingKeys) -> Double? {
            if let value = try? container.decodeIfPresent(Double.self, forKey: key) { return value }
            if let str = try? container.decodeIfPresent(String.self, forKey: key), let value = Double(str) { return value }
            return nil
        }
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: RootCodingKeys.self)
        text = try c.decodeIfPresent(String.self, forKey: .text)
        let symbol = try c.decodeIfPresent(String.self, forKey: .symbol) ?? ""
        contractSecurity = try c.decodeIfPresent(String.self, forKey: .contractSecurity)
        honeypotRisk = try c.decodeIfPresent(String.self, forKey: .honeypotRisk)

        if let stats = try c.decodeIfPresent(StatsPayload.self, forKey: .stats) {
            marketCap = stats.marketCap.map { "$" + Self.formatLargeNumber($0) }
            circulatingSupply = stats.supply.map { Self.formatLargeNumber($0) + (symbol.isEmpty ? "" : " " + symbol) }
            totalSupply = stats.totalSupply.map { Self.formatLargeNumber($0) + (symbol.isEmpty ? "" : " " + symbol) }
        } else {
            marketCap = nil
            circulatingSupply = nil
            totalSupply = nil
        }
    }

    private static func formatLargeNumber(_ value: Double) -> String {
        if value >= 1_000_000_000 {
            return String(format: "%.2fB", value / 1_000_000_000)
        }
        if value >= 1_000_000 {
            return String(format: "%.2fM", value / 1_000_000)
        }
        if value >= 1_000 {
            return String(format: "%.2fK", value / 1_000)
        }
        return String(format: "%.2f", value)
    }
}
