//
//  FeeBannerView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 23.01.2026.
//

import SwiftUI

struct FeeBannerView: View {
    let text: String
    let imageURL: URL?
    let currencyCode: String?
    let showsClose: Bool
    let showsBuyButton: Bool
    let onClose: (() -> Void)?
    let onBuy: (() -> Void)?
    
    init(
        text: String,
        imageURL: URL? = nil,
        currencyCode: String? = nil,
        showsClose: Bool = false,
        showsBuyButton: Bool = false,
        onClose: (() -> Void)? = nil,
        onBuy: (() -> Void)? = nil
    ) {
        self.text = text
        self.imageURL = imageURL
        self.currencyCode = currencyCode
        self.showsClose = showsClose
        self.showsBuyButton = showsBuyButton
        self.onClose = onClose
        self.onBuy = onBuy
    }
    
    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(Color.primaryGreen.opacity(0.12))
                    .frame(width: 30, height: 30)
                
                if let imageURL {
                    RemoteImageView(imageUrl: imageURL, currencyCode: currencyCode)
                        .frame(width: 28, height: 28)
                        .clipShape(Circle())
                }
            }
            
            VStack(alignment: .leading, spacing: 6) {
                Text(text)
                    .customFont(font: .robotoRegular, size: .footnote)
                    .foregroundStyle(.primaryText)
                    .fixedSize(horizontal: false, vertical: true)
                
                if showsBuyButton {
                    Button {
                        onBuy?()
                    } label: {
                        HStack(alignment: .center, spacing: 8) {
                            Text("Buy UEXC")
                                .customFont(font: .robotoBold, size: .footnote)
                                .foregroundColor(Color.black)
                            
                            Image(.arrowForwardIc)
                                .resizable()
                                .scaledToFill()
                                .foregroundStyle(Color.black)
                                .frame(width: 4, height: 16)
                        }
                        .frame(maxWidth: 110)
                        .foregroundStyle(.primaryButtonText)
                        .padding(.vertical, 5)
                        .padding(.horizontal, 13)
                        .background(
                            LinearGradient(
                                gradient: Gradient(colors: [Color.primaryGreen, Color.primaryBlue]),
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .clipShape(Capsule())
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            
            if showsClose {
                Button {
                    onClose?()
                } label: {
                    Image(systemName: "xmark")
                        .foregroundStyle(.primaryGrayIcons)
                        .font(.system(size: 12, weight: .medium))
                        .padding(8)
                        .background(Color.white.opacity(0.08))
                        .cornerRadius(7, corners: .allCorners)
                }
            }
        }
        .padding(.vertical, 10)
        .padding(.horizontal, 20)
        .background(
            LinearGradient(
                gradient: Gradient(colors: [
                    Color.primaryGreen.opacity(0.12),
                    Color.primaryBlue.opacity(0.08)
                ]),
                startPoint: .leading,
                endPoint: .trailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

