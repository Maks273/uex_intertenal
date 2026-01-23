//
//  PaymentMethodCardView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 23.01.2026.
//

import SwiftUI

struct PaymentMethodCardView: View {
    let method: CashPaymentMethod
    
    var body: some View {
        HStack(alignment: .center,spacing: 15) {
            Spacer()
            paymentIcon
            
            Text(method.title)
                .customFont(font: .robotoBold, size: .title2)
                .foregroundStyle(.primaryText)
            
            Spacer()
        }
        .padding(.vertical, 16)
        .padding(.horizontal, 20)
        .background(Color.white.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
    
    private var paymentIcon: some View {
        ZStack {
            Circle()
                .fill(Color.primaryGreenBorder.opacity(0.12))
                .frame(width: 52, height: 52)
            
            Image(iconName)
                .resizable()
                .scaledToFit()
                .frame(width: 50, height: 50)
        }
    }
    
    private var iconName: String {
        switch method.type {
        case .paypal:
            return "p.circle.fill"
        case .zelle:
            return "z.circle.fill"
        case .bank, .wire:
            return "building.columns.fill"
        case .card:
            return "creditcard.fill"
        }
    }
}

struct PaymentMethodCardView_Previews: PreviewProvider {
    static var previews: some View {
        VStack(spacing: 12) {
            PaymentMethodCardView(method: CashPaymentMethod(type: .paypal, title: "PAYPAL", subtitle: "alexsandr.jonson@example.com"))
            PaymentMethodCardView(method: CashPaymentMethod(type: .zelle, title: "ZELLE", subtitle: "+380 956 567 880"))
            PaymentMethodCardView(method: CashPaymentMethod(type: .bank, title: "BANK", subtitle: "Bank of America"))
        }
        .padding()
        .background(Color.primaryBackground)
    }
}


