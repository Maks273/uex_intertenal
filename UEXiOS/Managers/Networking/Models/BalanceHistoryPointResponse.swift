//
//  BalanceHistoryPointResponse.swift
//  UEXiOS
//
//  Created by Maks Paidych on 20.01.2026.
//

import Foundation

struct BalanceHistoryPointResponse: Decodable {
    let date: Date
    let value: Decimal

    enum CodingKeys: String, CodingKey {
        case date
        case time
        case timestamp
        case createdAt = "created_at"
        case day
        case value
        case balance
        case amount
        case balanceUsd = "balance_usd"
        case usd
    }

    init(date: Date, value: Decimal) {
        self.date = date
        self.value = value
    }

    init(from decoder: Decoder) throws {
        if var unkeyed = try? decoder.unkeyedContainer() {
            let decodedValue = Self.decodeDecimal(from: &unkeyed) ?? Decimal(0)
            let decodedDate = Self.decodeDate(from: &unkeyed) ?? Date()
            value = decodedValue
            date = decodedDate
            return
        }

        let container = try decoder.container(keyedBy: CodingKeys.self)
        value = Self.decodeValue(from: container)
        date = Self.decodeDate(from: container) ?? Date()
    }

    private static func decodeValue(from container: KeyedDecodingContainer<CodingKeys>) -> Decimal {
        if let value = decodeDecimal(from: container, forKey: .value) { return value }
        if let value = decodeDecimal(from: container, forKey: .balance) { return value }
        if let value = decodeDecimal(from: container, forKey: .amount) { return value }
        if let value = decodeDecimal(from: container, forKey: .balanceUsd) { return value }
        if let value = decodeDecimal(from: container, forKey: .usd) { return value }
        return Decimal(0)
    }

    private static func decodeDate(from container: KeyedDecodingContainer<CodingKeys>) -> Date? {
        if let timestamp = decodeTimestamp(from: container, forKey: .timestamp) { return timestamp }
        if let timestamp = decodeTimestamp(from: container, forKey: .time) { return timestamp }
        if let timestamp = decodeTimestamp(from: container, forKey: .date) { return timestamp }
        if let timestamp = decodeTimestamp(from: container, forKey: .createdAt) { return timestamp }
        if let timestamp = decodeTimestamp(from: container, forKey: .day) { return timestamp }
        return decodeDateString(from: container)
    }

    private static func decodeDecimal(
        from container: KeyedDecodingContainer<CodingKeys>,
        forKey key: CodingKeys
    ) -> Decimal? {
        if let decimal = try? container.decode(Decimal.self, forKey: key) { return decimal }
        if let string = try? container.decode(String.self, forKey: key),
           let decimal = Decimal(string: string, locale: Locale(identifier: "en_US_POSIX")) {
            return decimal
        }
        if let double = try? container.decode(Double.self, forKey: key) {
            return Decimal(double)
        }
        if let int = try? container.decode(Int.self, forKey: key) {
            return Decimal(int)
        }
        return nil
    }

    private static func decodeDecimal(
        from container: inout UnkeyedDecodingContainer
    ) -> Decimal? {
        if let decimal = try? container.decode(Decimal.self) { return decimal }
        if let string = try? container.decode(String.self),
           let decimal = Decimal(string: string, locale: Locale(identifier: "en_US_POSIX")) {
            return decimal
        }
        if let double = try? container.decode(Double.self) {
            return Decimal(double)
        }
        if let int = try? container.decode(Int.self) {
            return Decimal(int)
        }
        return nil
    }

    private static func decodeTimestamp(
        from container: KeyedDecodingContainer<CodingKeys>,
        forKey key: CodingKeys
    ) -> Date? {
        if let double = try? container.decode(Double.self, forKey: key) {
            return dateFromTimestamp(double)
        }
        if let int = try? container.decode(Int.self, forKey: key) {
            return dateFromTimestamp(Double(int))
        }
        if let string = try? container.decode(String.self, forKey: key),
           let double = Double(string) {
            return dateFromTimestamp(double)
        }
        return nil
    }

    private static func dateFromTimestamp(_ value: Double) -> Date {
        let seconds = value > 1_000_000_000_000 ? value / 1000 : value
        return Date(timeIntervalSince1970: seconds)
    }

    private static func decodeDateString(from container: KeyedDecodingContainer<CodingKeys>) -> Date? {
        let formatter = ISO8601DateFormatter()
        let altFormatter = DateFormatter()
        altFormatter.locale = Locale(identifier: "en_US_POSIX")
        altFormatter.timeZone = TimeZone(secondsFromGMT: 0)
        altFormatter.dateFormat = "yyyy-MM-dd"

        let possibleKeys: [CodingKeys] = [.date, .createdAt, .day]
        for key in possibleKeys {
            if let string = try? container.decode(String.self, forKey: key) {
                if let date = formatter.date(from: string) {
                    return date
                }
                if let date = altFormatter.date(from: string) {
                    return date
                }
            }
        }
        return nil
    }

    private static func decodeDate(from container: inout UnkeyedDecodingContainer) -> Date? {
        if let double = try? container.decode(Double.self) {
            return dateFromTimestamp(double)
        }
        if let int = try? container.decode(Int.self) {
            return dateFromTimestamp(Double(int))
        }
        if let string = try? container.decode(String.self),
           let double = Double(string) {
            return dateFromTimestamp(double)
        }
        return nil
    }
}

