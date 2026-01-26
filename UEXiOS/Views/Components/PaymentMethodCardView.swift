//
//  PaymentMethodCardView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 23.01.2026.
//

import SwiftUI

struct PaymentMethodCardView: View {
    let method: CashPaymentMethod
    var imageURL: URL? = nil
    
    var body: some View {
        HStack(alignment: .center,spacing: 15) {
            Spacer()
            paymentIcon
            
            Text(method.title)
                .customFont(font: .robotoBold, size: .title2)
                .foregroundStyle(.primaryText)
            
            Spacer()
        }
        .padding(.vertical, 25)
        .padding(.horizontal, 20)
        .background(Color.white.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .onAppear {
            if let imageURL {
                print("PaymentMethodCardView: imageURL=\(imageURL.absoluteString) title=\(method.title)")
            } else {
                print("PaymentMethodCardView: imageURL is nil title=\(method.title)")
            }
        }
    }
    
    private var paymentIcon: some View {
        ZStack {
            Circle()
                .fill(Color.primaryGreenBorder.opacity(0.12))
                .frame(width: 52, height: 52)
            
            if let imageURL {
                RemoteImageView(imageUrl: imageURL, currencyCode: method.title, useWebSVG: true)
                    .frame(width: 48, height: 48)
                    .clipShape(Circle())
            }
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


