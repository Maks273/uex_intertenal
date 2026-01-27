//
//  PaymentMethodListCardView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 26.01.2026.
//

import SwiftUI

struct PaymentMethodListCardView: View {
    let method: WithdrawalSettingItem
    
    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            methodIcon
            
            VStack(alignment: .leading, spacing: 9) {
                Text(method.label.uppercased())
                    .customFont(font: .robotoBold, size: .body)
                    .foregroundStyle(.primaryText)
                
                VStack(spacing: 5) {
                    if let email = method.email, !email.isEmpty {
                        Text(email)
                            .customFont(font: .robotoRegular, size: .body)
                            .foregroundStyle(.primaryText)
                    }
                    
                    if let phone = method.phone, !phone.isEmpty {
                        Text(phone)
                            .customFont(font: .robotoRegular, size: .body)
                            .foregroundStyle(.primaryText)
                    }
                }
            }
            .padding(.top, 6)
            
            Spacer()
            
                /*
            Button(action: {}) {
                Image(systemName: "ellipsis")
                    .foregroundStyle(.primaryGrayIcons)
                    .padding(.top, 6)
            }
            .buttonStyle(.plain)
                 */
        }
        .padding(10)
        .background(Color.white.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
    
    private var methodIcon: some View {
        ZStack {
            Circle()
                .fill(Color.primaryGreen.opacity(0.08))
                .frame(width: 38, height: 38)
            
            RemoteImageView(imageUrl: method.logoUrl, currencyCode: method.label, useWebSVG: true)
                .background(Color.white.opacity(0.08))
                .clipShape(RoundedRectangle(cornerRadius: 17))
                .frame(width: 34, height: 34)
        }
    }
}


