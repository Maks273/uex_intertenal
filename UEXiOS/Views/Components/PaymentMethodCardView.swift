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

    private var isLogoOnly: Bool { method.title.isEmpty }
    private var isZelleLogoOnly: Bool { isLogoOnly && method.type == .zelle }

    var body: some View {
        HStack(alignment: .center, spacing: 15) {
            Spacer()
            if !isLogoOnly {
                paymentIcon
            } else {
                logoOnlyIcon
            }
            if !method.title.isEmpty {
                Text(method.title)
                    .customFont(font: .robotoBold, size: .title2)
                    .foregroundStyle(.primaryText)
            }
            Spacer()
        }
        .padding(.vertical, 25)
        .padding(.horizontal, 20)
        .background(Color.white.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
    
    private var paymentIcon: some View {
        ZStack {
            Circle()
                .fill(Color.primaryGreenBorder)
                .frame(width: 52, height: 52)
            paymentMethodImage
        }
    }

    private var logoOnlyIcon: some View {
        paymentMethodImage
    }

    @ViewBuilder
    private var paymentMethodImage: some View {
        if let imageURL {
            RemoteImageView(imageUrl: imageURL, currencyCode: method.title.isEmpty ? method.type.rawValue : method.title, useWebSVG: true)
                .frame(width: 48, height: 48)
                .clipShape(Circle())
        } else if let defaultImageName = method.type.defaultPaymentMethodImageName {
            Image(defaultImageName)
                .resizable()
                .scaledToFit()
                .frame(width: 48, height: 48)
                .clipShape(Circle())
        }
    }
}

struct PaymentMethodCardView_Previews: PreviewProvider {
    static var previews: some View {
        VStack(spacing: 12) {
            PaymentMethodCardView(method: CashPaymentMethod(type: .paypal, title: "PAYPAL", subtitle: "alexsandr.jonson@example.com"))
            PaymentMethodCardView(method: CashPaymentMethod(type: .zelle, title: "ZELLE", subtitle: "+380 956 567 880"))
            PaymentMethodCardView(method: CashPaymentMethod(type: .zelle, title: "", subtitle: "zellepay@uexapp.com"))
                .previewDisplayName("Zelle (logo only, Figma)")
            PaymentMethodCardView(method: CashPaymentMethod(type: .bank, title: "BANK", subtitle: "Bank of America"))
        }
        .padding()
        .background(Color.primaryBackground)
    }
}


