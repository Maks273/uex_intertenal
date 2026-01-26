//
//  PaymentMethodSelectionRowView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 23.01.2026.
//

import SwiftUI

struct PaymentMethodSelectionRowView: View {
    let title: String
    let detail: String?
    var isSelected: Bool = false
    
    var body: some View {
        HStack(spacing: 10) {
            Text(title)
                .customFont(font: .robotoBold, size: .headline)
                .foregroundStyle(.primaryText)
            
            if let detail, !detail.isEmpty {
                Text(detail)
                    .customFont(font: .robotoRegular, size: .headline)
                    .foregroundStyle(.primaryText)
                    .lineLimit(1)
            }
            Spacer()
            
        }
        .padding(.vertical, 12.5)
        .contentShape(Rectangle())
    }
}

struct PaymentMethodSelectionRowView_Previews: PreviewProvider {
    static var previews: some View {
        VStack(spacing: 0) {
            PaymentMethodSelectionRowView(title: "Zelle", detail: "test123@gmail.com")
            Divider().background(Color.white.opacity(0.06))
            PaymentMethodSelectionRowView(title: "PayPal Express", detail: "test26@gmail.com", isSelected: true)
        }
        .padding()
        .background(Color.primaryBackground)
    }
}

