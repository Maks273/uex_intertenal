//
//  WithdrawCashModels.swift
//  UEXiOS
//
//  Created by Maks Paidych on 23.01.2026.
//

import Foundation

struct WithdrawalPaymentMethodResponse: Codable, Identifiable {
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

struct WithdrawalSettingItem: Identifiable, Equatable {
    let id: Int
    let paymentMethodId: Int
    let label: String
    let img: String?
    let email: String?
    let phone: String?
    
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

