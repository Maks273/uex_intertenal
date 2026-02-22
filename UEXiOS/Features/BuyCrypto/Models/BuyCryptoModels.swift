//
//  BuyCryptoModels.swift
//  UEXiOS
//

import Foundation

struct BuyCryptoPaymentMethodItem: Identifiable, Equatable {
    let id: String
    let title: String
    let subtitle: String?
    let feeText: String
    let depositMethodId: Int?
    
    init(id: String, title: String, subtitle: String? = nil, feeText: String, depositMethodId: Int? = nil) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.feeText = feeText
        self.depositMethodId = depositMethodId
    }
}

enum BuyCryptoInstantPaymentAlias {
    private static let allowedLowercased: Set<String> = ["stripe", "paypal", "visa/mastercard", "visa", "mastercard"]
    
    static func isInstant(alias: String?) -> Bool {
        guard let a = alias?.lowercased().trimmingCharacters(in: .whitespacesAndNewlines), !a.isEmpty else { return false }
        if allowedLowercased.contains(a) { return true }
        if a.contains("stripe") || a.contains("paypal") { return true }
        if a.contains("visa") || a.contains("mastercard") { return true }
        return false
    }
}

/// Fee payment currency: UEXC or USD.
enum BuyCryptoFeePaymentOption: String, CaseIterable {
    case uexc = "UEXC"
    case usd = "USD"
}
