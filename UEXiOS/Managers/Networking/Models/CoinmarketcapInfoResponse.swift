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

struct CoinmarketcapInfoData: Decodable {
    let marketCap: String?
    let circulatingSupply: String?
    let totalSupply: String?
    let contractSecurity: String?
    let honeypotRisk: String?

    enum CodingKeys: String, CodingKey {
        case marketCap = "market_cap"
        case circulatingSupply = "circulating_supply"
        case totalSupply = "total_supply"
        case contractSecurity = "contract_security"
        case honeypotRisk = "honeypot_risk"
    }
}
