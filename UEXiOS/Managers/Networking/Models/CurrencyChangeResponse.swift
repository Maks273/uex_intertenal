//
//  CurrencyChangeResponse.swift
//  UEXiOS
//

import Foundation

struct CurrencyChangeByIntervalRequest: Encodable {
    let currencyId: Int
    let interval: String
    enum CodingKeys: String, CodingKey {
        case currencyId = "currency_id"
        case interval
    }
}

struct CurrencyChangeByIntervalResponse: Decodable {
    let data: CurrencyChangeByIntervalData?
}

struct CurrencyChangeByIntervalData: Decodable {
    let currency: Int?
    let interval: String?
    let nowPrice: String?
    let priceByInterval: String?
    let changePercent: String?

    enum CodingKeys: String, CodingKey {
        case currency, interval
        case nowPrice = "now_price"
        case priceByInterval = "price_by_interval"
        case changePercent = "change_percent"
    }

    var nowPriceDecimal: Decimal { Decimal(string: nowPrice ?? "0") ?? 0 }
    var priceByIntervalDecimal: Decimal { Decimal(string: priceByInterval ?? "0") ?? 0 }
}
