//
//  HoldDetailSheetView.swift
//  UEXiOS
//

import SwiftUI


struct HoldDetailSheetView: View {
    let hold: UexHoldItem
    let currencyCode: String
    var currencyId: Int? = nil
    let variant: HoldDetailVariant
    /// Type label from BE (e.g. "Referral Bonus", "Deposit") for first key-value row.
    let typeTitle: String
    /// Optional type-specific description shown at bottom.
    var typeDescription: String? = nil
    /// Formatted date string (e.g. "03/01/2026 12:00 PM") when available.
    var dateString: String? = nil
    /// Processing time (e.g. "up to 1-3 days", "3 days").
    let processingTimeString: String
    /// For Deposit: "Visa/Mastercard". Nil for other types.
    var paymentMethodString: String? = nil
    /// For .assetsReserved: asset label, quantity, delivery address, status, estimated delivery.
    var assetLabel: String? = nil
    var quantityText: String? = nil
    var deliveryAddress: String? = nil
    var statusText: String? = nil
    var estimatedDeliveryText: String? = nil
    let onDismiss: () -> Void
    
    private var currencyEntry: UexHoldCurrency? {
        hold.currencies?.first { $0.currencyCode == currencyCode }
    }
    
    private var displayAmount: Decimal? {
        if hold.currencyId?.value == currencyId, let amount = hold.amount?.value { return amount }
        return currencyEntry?.amount?.value ?? currencyEntry?.usdAmount?.value
    }
    
    private var amountText: String {
        guard let amt = displayAmount else { return "—" }
        return (NumberFormatterCache.amount.string(from: amt as NSDecimalNumber) ?? "\(amt)") + " " + currencyCode
    }
    
    private var sheetTitle: String {
        switch variant {
        case .fundsOnHold: return "Funds on hold"
        case .assetsReserved: return "Assets reserved for delivery"
        }
    }
    
    private var introText: String {
        switch variant {
        case .fundsOnHold: return "These funds can't be used until the hold is released."
        case .assetsReserved: return "These assets are reserved while your physical delivery is being processed."
        }
    }
    
    private var totalLabel: String {
        switch variant {
        case .fundsOnHold: return "Total on hold:"
        case .assetsReserved: return "Total reserved:"
        }
    }
    
    private let listContainerBackground = Color.white.opacity(0.06)
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            SheetHeaderView(title: sheetTitle, onClose: onDismiss)
            
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text(introText)
                        .customFont(font: .robotoRegular, size: .body)
                        .foregroundStyle(.primaryText)
                        .multilineTextAlignment(.center)
                    
                    VStack(alignment: .leading, spacing: 6) {
                        Text(totalLabel)
                            .customFont(font: .robotoBold, size: .body)
                            .foregroundStyle(.primaryText)
                        Text(amountText)
                            .customFont(font: .robotoBold, size: .titleXL)
                            .foregroundStyle(.primaryText)
                    }
                    
                    if variant == .assetsReserved, let assetLabel, let quantityText, let statusText, let estimatedDeliveryText {
                        KeyValueListView(backgroundColor: listContainerBackground) {
                            KeyValueRowView(title: "Asset", value: assetLabel, showsDivider: true)
                            KeyValueRowView(title: "Quantity", value: quantityText, showsDivider: true)
                            if let deliveryAddress {
                                KeyValueRowView(title: "Delivery address", value: deliveryAddress, showsDivider: true)
                            }
                            if let dateString {
                                KeyValueRowView(title: "Order date", value: dateString, showsDivider: true)
                            }
                            KeyValueRowView(title: "Status", value: statusText, showsDivider: true)
                            KeyValueRowView(title: "Estimated delivery", value: estimatedDeliveryText, showsDivider: true)
                            
                            if let typeDescription {
                                Text(typeDescription)
                                    .customFont(font: .robotoRegular, size: .body)
                                    .foregroundStyle(.secondaryText)
                            }
                        }
                    } else {
                        KeyValueListView(backgroundColor: listContainerBackground) {
                            KeyValueRowView(title: typeTitle, value: amountText, showsDivider: true)
                            if let paymentMethodString {
                                KeyValueRowView(title: "Payment Method", value: paymentMethodString, showsDivider: true)
                            }
                            if let dateString {
                                KeyValueRowView(title: "Date", value: dateString, showsDivider: true)
                            }
                            KeyValueRowView(title: "Processing time:", value: processingTimeString, showsDivider: true)
                            
                            if let typeDescription {
                                Text(typeDescription)
                                    .customFont(font: .robotoRegular, size: .body)
                                    .foregroundStyle(.secondaryText)
                            }
                        }
                    }
                }
                .padding(.horizontal, 23)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(Color.primaryBackground)
    }
}

// MARK: - Previews

private func previewHold(amount: Decimal, currencyId: Int, depositAt: String? = "2026-03-01T12:00:00") -> UexHoldItem {
    UexHoldItem(
        amount: amount,
        currencyId: currencyId,
        type: nil,
        typeName: nil,
        holdDays: nil,
        depositAt: depositAt
    )
}

#Preview("Hold – Referral Bonus") {
    HoldDetailSheetView(
        hold: previewHold(amount: 50, currencyId: 1),
        currencyCode: "USDT",
        currencyId: 1,
        variant: .fundsOnHold,
        typeTitle: "Referral Bonus",
        typeDescription: "Referral bonus funds are on hold until eligibility conditions are met.",
        dateString: "03/01/2026 12:00 PM",
        processingTimeString: "up to 1-3 days",
        paymentMethodString: nil,
        onDismiss: {}
    )
}

#Preview("Hold – Deposit") {
    HoldDetailSheetView(
        hold: previewHold(amount: 250, currencyId: 2),
        currencyCode: "USD",
        currencyId: 2,
        variant: .fundsOnHold,
        typeTitle: "Deposit",
        typeDescription: "Funds are on hold while the card payment is being processed and verified.",
        dateString: "03/01/2026 12:00 PM",
        processingTimeString: "up to 1-3 days",
        paymentMethodString: "Visa/Mastercard",
        onDismiss: {}
    )
}

#Preview("Hold – Assets reserved for delivery") {
    HoldDetailSheetView(
        hold: previewHold(amount: 1, currencyId: 10),
        currencyCode: "XAU",
        currencyId: 10,
        variant: .assetsReserved,
        typeTitle: "Gold delivery",
        typeDescription: "Gold is reserved and cannot be traded, exchanged, or transferred until delivery is completed.",
        dateString: "03/01/2026 12:00 PM",
        processingTimeString: "5-10 business days",
        assetLabel: "Gold (XAU)",
        quantityText: "1 oz",
        deliveryAddress: "John Smith, +123456789901\nOrlo 5, Apt 7\nLos Angeles, CA 12345\nUnited States",
        statusText: "Processing",
        estimatedDeliveryText: "5-10 business days",
        onDismiss: {}
    )
}
