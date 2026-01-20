//
//  UexHoldsResponse.swift
//  UEXiOS
//
//  Created by Maks Paidych on 20.01.2026.
//

import Foundation

struct UexHoldsResponse: Codable {
    let status: Bool
    let data: UexHoldsData
}

struct UexHoldsData: Codable {
    let holds: [UexHoldItem]?
    let totalAmount: FlexibleDecimal?
    let totalAmountUsd: FlexibleDecimal?
    let totalUexAmount: FlexibleDecimal?
    let count: FlexibleInt?

    init(
        holds: [UexHoldItem] = [],
        totalAmount: Decimal? = nil,
        totalAmountUsd: Decimal? = nil,
        totalUexAmount: Decimal? = nil,
        count: Int? = nil
    ) {
        self.holds = holds
        self.totalAmount = totalAmount.map { FlexibleDecimal($0) }
        self.totalAmountUsd = totalAmountUsd.map { FlexibleDecimal($0) }
        self.totalUexAmount = totalUexAmount.map { FlexibleDecimal($0) }
        self.count = count.map { FlexibleInt($0) }
    }
}

struct UexHoldItem: Codable {
    let type: FlexibleInt?
    let typeName: String?
    let holdDays: FlexibleInt?
    let totalAmountUsd: FlexibleDecimal?
    let currencies: [UexHoldCurrency]?

    init(
        type: Int?,
        typeName: String?,
        holdDays: Int?,
        totalAmountUsd: Decimal?,
        currencies: [UexHoldCurrency]?
    ) {
        self.type = type.map { FlexibleInt($0) }
        self.typeName = typeName
        self.holdDays = holdDays.map { FlexibleInt($0) }
        self.totalAmountUsd = totalAmountUsd.map { FlexibleDecimal($0) }
        self.currencies = currencies
    }
}

struct UexHoldCurrency: Codable {
    let currencyId: FlexibleInt?
    let currencyCode: String?
    let currencyFrom: String?
    let currencyTo: String?
    let amount: FlexibleDecimal?
    let usdAmount: FlexibleDecimal?

    init(
        currencyId: Int? = nil,
        currencyCode: String? = nil,
        currencyFrom: String? = nil,
        currencyTo: String? = nil,
        amount: Decimal?,
        usdAmount: Decimal?
    ) {
        self.currencyId = currencyId.map { FlexibleInt($0) }
        self.currencyCode = currencyCode
        self.currencyFrom = currencyFrom
        self.currencyTo = currencyTo
        self.amount = amount.map { FlexibleDecimal($0) }
        self.usdAmount = usdAmount.map { FlexibleDecimal($0) }
    }
}

struct FlexibleDecimal: Codable {
    let value: Decimal

    init(_ value: Decimal) {
        self.value = value
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        if let decimal = try? container.decode(Decimal.self) {
            value = decimal
            return
        }
        if let string = try? container.decode(String.self),
           let decimal = Decimal(string: string, locale: Locale(identifier: "en_US_POSIX")) {
            value = decimal
            return
        }
        if let double = try? container.decode(Double.self) {
            value = Decimal(double)
            return
        }
        if let int = try? container.decode(Int.self) {
            value = Decimal(int)
            return
        }
        value = Decimal(0)
    }
}

struct FlexibleInt: Codable {
    let value: Int

    init(_ value: Int) {
        self.value = value
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        if let int = try? container.decode(Int.self) {
            value = int
            return
        }
        if let string = try? container.decode(String.self),
           let int = Int(string) {
            value = int
            return
        }
        if let double = try? container.decode(Double.self) {
            value = Int(double)
            return
        }
        value = 0
    }
}

