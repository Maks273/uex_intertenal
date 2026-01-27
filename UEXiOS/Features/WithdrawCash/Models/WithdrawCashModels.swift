//
//  WithdrawCashModels.swift
//  UEXiOS
//
//  Created by Maks Paidych on 23.01.2026.
//

import Foundation

struct WithdrawalPaymentMethodResponse: Codable, Identifiable, Equatable {
    let id: Int
    let label: String
    let img: String?
}

struct WithdrawalSettingResponse: Codable, Identifiable {
    let id: Int
    let userId: Int
    let paymentMethodData: WithdrawalSettingPaymentMethodData
}

struct WithdrawalSettingPaymentMethodData: Codable {
    let paymentMethodId: Int
    let label: String
    let img: String?
    let data: WithdrawalSettingMetadata?
}

struct WithdrawalSettingMetadata: Codable {
    let email: String?
    let phone: String?
    let zelleId: String?
    let accountHolderName: String?
    let accountNumber: String?
    let bankName: String?
    let swiftCode: String?
    let countryId: Int?
    let countryName: String?

    enum CodingKeys: String, CodingKey {
        case email
        case phone
        case zelleId
        case accountHolderName
        case accountNumber
        case bankName
        case swiftCode
        case country
    }

    init(
        email: String?,
        phone: String?,
        zelleId: String? = nil,
        accountHolderName: String? = nil,
        accountNumber: String? = nil,
        bankName: String? = nil,
        swiftCode: String? = nil,
        countryId: Int? = nil,
        countryName: String? = nil
    ) {
        self.email = email
        self.phone = phone
        self.zelleId = zelleId
        self.accountHolderName = accountHolderName
        self.accountNumber = accountNumber
        self.bankName = bankName
        self.swiftCode = swiftCode
        self.countryId = countryId
        self.countryName = countryName
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        email = try container.decodeIfPresent(String.self, forKey: .email)
        phone = try container.decodeIfPresent(String.self, forKey: .phone)
        zelleId = try container.decodeIfPresent(String.self, forKey: .zelleId)
        accountHolderName = try container.decodeIfPresent(String.self, forKey: .accountHolderName)
        accountNumber = try container.decodeIfPresent(String.self, forKey: .accountNumber)
        bankName = try container.decodeIfPresent(String.self, forKey: .bankName)
        swiftCode = try container.decodeIfPresent(String.self, forKey: .swiftCode)
        countryId = try container.decodeIfPresent(Int.self, forKey: .country)
        countryName = countryId == nil ? try container.decodeIfPresent(String.self, forKey: .country) : nil
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encodeIfPresent(email, forKey: .email)
        try container.encodeIfPresent(phone, forKey: .phone)
        try container.encodeIfPresent(zelleId, forKey: .zelleId)
        try container.encodeIfPresent(accountHolderName, forKey: .accountHolderName)
        try container.encodeIfPresent(accountNumber, forKey: .accountNumber)
        try container.encodeIfPresent(bankName, forKey: .bankName)
        try container.encodeIfPresent(swiftCode, forKey: .swiftCode)
        if let countryId {
            try container.encode(countryId, forKey: .country)
        } else if let countryName {
            try container.encode(countryName, forKey: .country)
        }
    }
}

struct CreateWithdrawalSettingRequest: Codable {
    let paymentMethodId: Int
    let metadata: WithdrawalSettingMetadata
}

struct UpdateWithdrawalSettingRequest: Codable {
    let withdrawalsSettingId: Int
    let metadata: WithdrawalSettingMetadata
}

struct DeleteWithdrawalSettingRequest: Codable {
    let withdrawalsSettingId: Int
}

struct AllowWithdrawalCurrenciesRequest: Codable {
    let paymentMethodId: Int
}

struct CheckFiatWithdrawalLimitRequest: Codable {
    let currencyId: Int
    let withdrawalsSettingId: Int
    let amount: String
    let feeOtherCurrency: Bool
}

struct FiatWithdrawalLimitResponse: Codable {
    let chargePercentageFee: String?
    let fixPercentageFee: String?
    let totalFee: String?
    let minLimit: String?
    let maxLimit: String?
    let feeOtherCurrency: [WithdrawalFeeCurrency]?
}

struct WithdrawalFeeCurrency: Codable, Identifiable {
    let id: Int
    let code: String
    let amount: String
}

struct CreateFiatWithdrawalRequest: Codable {
    let currencyId: Int
    let withdrawalsSettingId: Int
    let amount: String
    let oneTimePassword: String
    let feeOtherCurrency: Bool
}

struct FiatWithdrawalCreateResponse: Codable {
    let amount: String
}

struct WithdrawalLimitsDayResponse: Codable {
    let residue: String
}

struct WithdrawalLimitsResponse: Codable {
    let tier0: String?
    let tier1: String?
    let tier2: String?
    
    enum CodingKeys: String, CodingKey {
        case tier0 = "tier_0"
        case tier1 = "tier_1"
        case tier2 = "tier_2"
    }
}

struct CountryResponse: Codable, Identifiable {
    let id: Int
    let shortName: String?
    let name: String?
    let iso3: String?
    let numberCode: Int?
    let phoneCode: Int?
    
    enum CodingKeys: String, CodingKey {
        case id
        case shortName = "short_name"
        case name
        case iso3
        case numberCode = "number_code"
        case phoneCode = "phone_code"
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        id = CountryResponse.decodeInt(from: container, forKey: .id) ?? 0
        shortName = try container.decodeIfPresent(String.self, forKey: .shortName)
        name = try container.decodeIfPresent(String.self, forKey: .name)
        iso3 = try container.decodeIfPresent(String.self, forKey: .iso3)
        numberCode = CountryResponse.decodeInt(from: container, forKey: .numberCode)
        phoneCode = CountryResponse.decodeInt(from: container, forKey: .phoneCode)
    }
    
    init(
        id: Int,
        shortName: String? = nil,
        name: String? = nil,
        iso3: String? = nil,
        numberCode: Int? = nil,
        phoneCode: Int? = nil
    ) {
        self.id = id
        self.shortName = shortName
        self.name = name
        self.iso3 = iso3
        self.numberCode = numberCode
        self.phoneCode = phoneCode
    }
    
    private static func decodeInt(from container: KeyedDecodingContainer<CodingKeys>, forKey key: CodingKeys) -> Int? {
        if let intValue = try? container.decodeIfPresent(Int.self, forKey: key) {
            return intValue
        }
        if let stringValue = try? container.decodeIfPresent(String.self, forKey: key) {
            return Int(stringValue)
        }
        return nil
    }
}

struct WithdrawalSettingItem: Identifiable, Equatable {
    let id: Int
    let paymentMethodId: Int
    let label: String
    let img: String?
    let email: String?
    let phone: String?
    let accountHolderName: String?
    let accountNumber: String?
    let bankName: String?
    let swiftCode: String?
    let countryId: Int?
    let countryName: String?
    
    var type: CashPaymentMethodType {
        let lowercased = label.lowercased()
        if lowercased.contains("wire") {
            return .wire
        }
        if lowercased.contains("paypal") {
            return .paypal
        }
        if lowercased.contains("zelle") {
            return .zelle
        }
        if lowercased.contains("card") {
            return .card
        }
        return .bank
    }
    
    var displayMethod: CashPaymentMethod {
        let subtitle = email ?? phone
        return CashPaymentMethod(id: id, type: type, title: label.uppercased(), subtitle: subtitle, detail: phone)
    }
    
    var logoUrl: URL? {
        ImageManager.shared.paymentMethodImageUrl(for: img)
    }
}

extension CurrencyDetail: Equatable {
    static func == (lhs: CurrencyDetail, rhs: CurrencyDetail) -> Bool {
        lhs.id == rhs.id
    }
}

