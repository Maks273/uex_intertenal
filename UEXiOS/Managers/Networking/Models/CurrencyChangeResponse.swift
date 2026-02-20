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

/// APIManager uses keyDecodingStrategy = .convertFromSnakeCase, so keys arrive as camelCase.
struct CurrencyChangeByIntervalData: Decodable {
    let currency: Int?
    let interval: String?
    let nowPrice: String?
    let priceByInterval: String?
    let changePercent: String?
    let points: [CurrencyChangePoint]?

    enum CodingKeys: String, CodingKey {
        case currency, interval
        case nowPrice
        case priceByInterval
        case changePercent
        case points
    }

    var nowPriceDecimal: Decimal { Decimal(string: nowPrice ?? "0") ?? 0 }
    var priceByIntervalDecimal: Decimal { Decimal(string: priceByInterval ?? "0") ?? 0 }
}

struct CurrencyChangePoint: Decodable {
    let price: String
    let time: String

    var value: Decimal { Decimal(string: price) ?? 0 }
    var date: Date? {
        let formatter = DateFormatter()
        formatter.timeZone = TimeZone(identifier: "UTC")
        formatter.dateFormat = "yyyy-MM-dd HH:mm"
        if let d = formatter.date(from: time) { return d }
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.date(from: time)
    }
}
