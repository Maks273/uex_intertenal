//
//  BuyCryptoModels.swift
//  UEXiOS
//

import Foundation

/// Payment method option for Buy Crypto flow (UI-only; no API).
struct BuyCryptoPaymentMethodItem: Identifiable, Equatable {
    let id: String
    let title: String
    let subtitle: String?
    let feeText: String
}

/// Fee payment currency: UEXC or USD.
enum BuyCryptoFeePaymentOption: String, CaseIterable {
    case uexc = "UEXC"
    case usd = "USD"
}
