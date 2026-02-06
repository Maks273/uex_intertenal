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
                
                Group {
                    if method.type == .zelle {
                        if let zelleId = method.zelleId, !zelleId.isEmpty {
                            Text(zelleId)
                                .customFont(font: .robotoRegular, size: .body)
                                .foregroundStyle(.primaryText)
                        }
                    }
                    
                    else if method.type == .paypal {
                        if let email = method.email, !email.isEmpty {
                            Text(email)
                                .customFont(font: .robotoRegular, size: .body)
                                .foregroundStyle(.primaryText)
                        }
                    }
                    
                    else if method.type == .bank || method.type == .wire {
                        if let bankName = method.bankName, !bankName.isEmpty {
                            Text(bankName)
                                .customFont(font: .robotoRegular, size: .body)
                                .foregroundStyle(.primaryText)
                        } else if let accountName = method.accountName, !accountName.isEmpty {
                            Text(accountName)
                                .customFont(font: .robotoRegular, size: .body)
                                .foregroundStyle(.primaryText)
                        }
                    }
                    
                    else {
                        if let email = method.email, !email.isEmpty {
                            Text(email)
                                .customFont(font: .robotoRegular, size: .body)
                                .foregroundStyle(.primaryText)
                        } else if let phone = method.phone, !phone.isEmpty {
                            Text(phone)
                                .customFont(font: .robotoRegular, size: .body)
                                .foregroundStyle(.primaryText)
                        } else if let zelleId = method.zelleId, !zelleId.isEmpty {
                            Text(zelleId)
                                .customFont(font: .robotoRegular, size: .body)
                                .foregroundStyle(.primaryText)
                        } else if let wiseTag = method.wiseTag, !wiseTag.isEmpty {
                            Text(wiseTag)
                                .customFont(font: .robotoRegular, size: .body)
                                .foregroundStyle(.primaryText)
                        } else {
                            Text(method.label)
                                .customFont(font: .robotoRegular, size: .body)
                                .foregroundStyle(.primaryText)
                        }
                    }
                }
                
                if (method.type == .bank || method.type == .wire),
                   let accountName = method.accountName,
                   !accountName.isEmpty,
                   method.bankName?.isEmpty == false {
                    Text(accountName)
                        .customFont(font: .robotoRegular, size: .footnote)
                        .foregroundStyle(.secondaryText)
                        .padding(.top, 2)
                }
            }
            .padding(.top, 6)
            
            Spacer()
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
