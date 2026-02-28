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
    let accountName, bankBranchAddress: String?
    let country: Int?
    let swiftCode, bankBranchCity, bankName, bankBranchName: String?
    let accountNumber, zelleId, email, phone: String?
    let wiseTag: String?

    init(
        email: String?,
        phone: String?,
        zelleId: String?,
        accountName: String?,
        accountNumber: String?,
        bankName: String?,
        bankBranchName: String?,
        bankBranchCity: String?,
        bankBranchAddress: String?,
        swiftCode: String?,
        country: Int?,
        wiseTag: String? = nil
    ) {
        self.email = email
        self.phone = phone
        self.zelleId = zelleId
        self.accountName = accountName
        self.accountNumber = accountNumber
        self.bankName = bankName
        self.bankBranchName = bankBranchName
        self.bankBranchCity = bankBranchCity
        self.bankBranchAddress = bankBranchAddress
        self.swiftCode = swiftCode
        self.country = country
        self.wiseTag = wiseTag
    }

    var countryId: Int? {
        return country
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

/// Response from POST /api/withdrawal/fiat/check-limit.
/// API (snake_case) → decoder convertFromSnakeCase: charge_percentage_fee, fix_percentage_fee, total_fee, min_limit, max_limit, fee_other_currency.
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
    let code: String
    let feeOtherCurrency: Bool

    enum CodingKeys: String, CodingKey {
        case currencyId = "currency_id"
        case withdrawalsSettingId = "withdrawals_setting_id"
        case amount
        case oneTimePassword = "one_time_password"
        case code
        case feeOtherCurrency = "fee_other_currency"
    }

    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(currencyId, forKey: .currencyId)
        try c.encode(withdrawalsSettingId, forKey: .withdrawalsSettingId)
        try c.encode(amount, forKey: .amount)
        try c.encode(oneTimePassword, forKey: .oneTimePassword)
        try c.encode(code, forKey: .code)
        try c.encode(feeOtherCurrency, forKey: .feeOtherCurrency)
    }

    init(currencyId: Int, withdrawalsSettingId: Int, amount: String, oneTimePassword: String, code: String, feeOtherCurrency: Bool) {
        self.currencyId = currencyId
        self.withdrawalsSettingId = withdrawalsSettingId
        self.amount = amount
        self.oneTimePassword = oneTimePassword
        self.code = code
        self.feeOtherCurrency = feeOtherCurrency
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        currencyId = try c.decode(Int.self, forKey: .currencyId)
        withdrawalsSettingId = try c.decode(Int.self, forKey: .withdrawalsSettingId)
        amount = try c.decode(String.self, forKey: .amount)
        oneTimePassword = try c.decode(String.self, forKey: .oneTimePassword)
        code = try c.decodeIfPresent(String.self, forKey: .code) ?? oneTimePassword
        feeOtherCurrency = try c.decode(Bool.self, forKey: .feeOtherCurrency)
    }
}

struct SendEmailCodeRequest: Codable {
    let type: String
    let withdrawalsSettingId: Int
    let address: String

    enum CodingKeys: String, CodingKey {
        case type
        case withdrawalsSettingId = "withdrawals_setting_id"
        case address
    }
}

struct SendEmailCodeResponse: Codable {
    let isSent: Bool?
    let isCodeRequired: Bool?
    let message: String?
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

extension CountryResponse: Equatable {
    static func == (lhs: CountryResponse, rhs: CountryResponse) -> Bool {
        lhs.id == rhs.id
            && lhs.name == rhs.name
            && lhs.shortName == rhs.shortName
            && lhs.iso3 == rhs.iso3
            && lhs.numberCode == rhs.numberCode
            && lhs.phoneCode == rhs.phoneCode
    }
}

struct WithdrawalSettingItem: Identifiable, Equatable {
    let id: Int
    let paymentMethodId: Int
    let label: String
    let img: String
    let email: String?
    let phone: String?
    let zelleId: String?
    let wiseTag: String?
    let accountName: String?
    let accountNumber: String?
    let bankName: String?
    let branchName: String?
    let branchCity: String?
    let billingAddress: String?
    let swiftCode: String?
    let country: Int?
    
    var type: CashPaymentMethodType {
        let lowercased = label.lowercased()
        if lowercased.contains("paypal") {
            return .paypal
        }
        if lowercased.contains("zelle") {
            return .zelle
        }
        if lowercased.contains("wise") {
            return .wise
        }
        if lowercased.contains("wire") {
            return .wire
        }
        if lowercased.contains("wire") || lowercased.contains("bank") {
            return .bank
        }
        if lowercased.contains("card") {
            return .card
        }
        if lowercased.contains("applepay") || lowercased.contains("apple pay") {
            return .applePay
        }
        if lowercased.contains("googlepay") || lowercased.contains("google pay") {
            return .googlePay
        }
        return .bank
    }
    
    var displayMethod: CashPaymentMethod {
        let subtitle: String?
        switch type {
        case .zelle:
            subtitle = zelleId
        case .paypal:
            subtitle = email
        case .wise:
            subtitle = wiseTag
        case .bank, .wire:
            subtitle = bankName ?? accountName
        default:
            subtitle = email ?? phone ?? zelleId
        }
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
