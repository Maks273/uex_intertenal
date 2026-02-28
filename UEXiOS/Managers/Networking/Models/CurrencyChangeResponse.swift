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
        let trimmed = time.trimmingCharacters(in: .whitespacesAndNewlines)
        let formatter = DateFormatter()
        formatter.timeZone = TimeZone(identifier: "UTC")
        formatter.locale = Locale(identifier: "en_US_POSIX")
        let formats = [
            "yyyy-MM-dd HH:mm",
            "yyyy-MM-dd",
            "yyyy-MM-dd'T'HH:mm:ss.SSSZ",
            "yyyy-MM-dd'T'HH:mm:ssZ",
            "yyyy-MM-dd'T'HH:mm:ss",
            "yyyy-MM"
        ]
        for format in formats {
            formatter.dateFormat = format
            if let d = formatter.date(from: trimmed) { return d }
        }
        if let d = ISO8601DateFormatter().date(from: trimmed) { return d }
        return nil
    }
}
