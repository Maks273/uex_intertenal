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

struct UexHoldEntity: Codable {
    let id: Int
    let amount: Double
    let currencyCode: String?
    let currencyFrom: String?
    let currencyTo: String?
    let unlockAt: String
    
    var displayUnlockAt: String {
        return "Unlock at: \(unlockAt.formattedDateFromUTC(dateFormat: "yyyy-MM-dd'T'HH:mm:ssXXXXX"))"
    }
    
    var displayAmount: String {
        return "\(amount)".formattedDecimal(precision: 8) + " \(currencyCode ?? currencyFrom ?? "")"
    }
}

struct UexHoldItem: Codable {
    /// Flat API fields (GET /api/holds): amount, id, transaction_id, currency_id, type, deposit_at
    let amount: FlexibleDecimal?
    let id: FlexibleInt?
    let transactionId: FlexibleInt?
    let currencyId: FlexibleInt?
    let type: FlexibleInt?
    let typeName: String?
    let depositAt: String?
    /// Nested/legacy: hold days, total USD, per-currency breakdown
    let holdDays: FlexibleInt?
    let totalAmountUsd: FlexibleDecimal?
    let currencies: [UexHoldCurrency]?
    let items: [UexHoldEntity]?

    init(
        amount: Decimal? = nil,
        id: Int? = nil,
        transactionId: Int? = nil,
        currencyId: Int? = nil,
        type: Int? = nil,
        typeName: String? = nil,
        holdDays: Int? = nil,
        totalAmountUsd: Decimal? = nil,
        depositAt: String? = nil,
        currencies: [UexHoldCurrency]? = nil,
        items: [UexHoldEntity]? = nil
    ) {
        self.amount = amount.map { FlexibleDecimal($0) }
        self.id = id.map { FlexibleInt($0) }
        self.transactionId = transactionId.map { FlexibleInt($0) }
        self.currencyId = currencyId.map { FlexibleInt($0) }
        self.type = type.map { FlexibleInt($0) }
        self.typeName = typeName
        self.depositAt = depositAt
        self.holdDays = holdDays.map { FlexibleInt($0) }
        self.totalAmountUsd = totalAmountUsd.map { FlexibleDecimal($0) }
        self.currencies = currencies
        self.items = items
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

