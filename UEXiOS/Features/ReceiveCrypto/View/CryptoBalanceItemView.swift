//
//  CryptoBalanceItemView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 21.01.2026.
//

import SwiftUI


struct CryptoBalanceItemView: View {
    let title: String
    let isSelected: Bool
    let showTopDivider: Bool
    let imageURL: URL?
    let currencyCode: String
    let onTap: (() -> Void)
    
    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 0) {
                if showTopDivider {
                    Rectangle()
                        .frame(height: 1)
                        .foregroundStyle(.white.opacity(0.1))
                }
                
                HStack(alignment: .center, spacing: 10) {
                    if let imageURL {
                        RemoteImageView(imageUrl: imageURL, currencyCode: currencyCode)
                            .frame(width: 28, height: 28)
                            .clipShape(Circle())
                    }
                    
                    Text(title)
                        .customFont(font: .robotoBold, size: .headline)
                        .foregroundStyle(.primaryText)
                    
                    Spacer()
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 7.5)
                .background(isSelected ? Color.primaryBlue.opacity(0.1) : .clear)
                
                Rectangle()
                    .frame(height: 1)
                    .foregroundStyle(.white.opacity(0.1))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
    }
}
