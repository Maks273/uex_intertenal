//
//  FeeDetailsSectionView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 23.01.2026.
//

import SwiftUI

struct FeeOptionItem: Identifiable {
    let id: String
    let title: String
    let isSelected: Bool
    let onSelect: () -> Void
}

struct FeeDetailsSectionView: View {
    let exchangeRateText: String?
    let feeOptions: [FeeOptionItem]
    let totalFeeText: String
    var exchangeRateLabel: String = "Exchange rate"
    var feePaymentLabel: String = "Fee payment"
    var totalFeeLabel: String = "Total Fee"
    var isFeeOptionsEnabled: Bool = true
    var horizontalPadding: CGFloat = 0
    var topPadding: CGFloat = 0
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if let exchangeRateText {
                HStack(spacing: 5) {
                    Text(exchangeRateLabel)
                        .customFont(font: .robotoBold, size: .body)
                    
                    Spacer()
                    
                    Text(exchangeRateText)
                        .customFont()
                }
                .foregroundStyle(.primaryText)
                
                dividerLine
            }
            
            if !feeOptions.isEmpty {
                HStack(spacing: 12) {
                    Text(feePaymentLabel)
                        .customFont(font: .robotoBold, size: .body)
                        .foregroundStyle(.primaryText)
                    
                    Spacer()
                    
                    ForEach(feeOptions) { option in
                        feeOptionButton(option: option)
                    }
                }
                
                dividerLine
            }
            
            HStack {
                Text(totalFeeLabel)
                    .customFont(font: .robotoBold, size: .body)
                    .foregroundStyle(.primaryText)
                
                Spacer()
                
                Text(totalFeeText)
                    .customFont()
                    .foregroundStyle(.primaryText)
            }
        }
        .padding(.horizontal, horizontalPadding)
        .padding(.top, topPadding)
    }
    
    private var dividerLine: some View {
        Rectangle()
            .frame(height: 1)
            .foregroundStyle(Color.primaryGreenBorder.opacity(0.1))
    }
    
    private func feeOptionButton(option: FeeOptionItem) -> some View {
        Button {
            option.onSelect()
        } label: {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(Color.white.opacity(0.08))
                        .frame(width: 23, height: 23)
                    
                    Circle()
                        .stroke(option.isSelected ? Color.primaryBlue : Color.white.opacity(0.45), lineWidth: 2)
                        .frame(width: 12, height: 12)
                    
                    if option.isSelected {
                        Circle()
                            .fill(Color.primaryBlue)
                            .frame(width: 6, height: 6)
                    }
                }
                
                Text(option.title)
                    .customFont(font: .robotoBold, size: .headline)
                    .foregroundStyle(.primaryText)
                    .underline(false)
            }
            .padding(.vertical, 6)
            .padding(.horizontal, 8)
            .background(option.isSelected ? Color.white.opacity(0.12) : Color.clear)
            .clipShape(Capsule())
            .overlay(
                Capsule()
                    .stroke(Color.white.opacity(option.isSelected ? 0.2 : 0.0), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
        .disabled(!isFeeOptionsEnabled)
        .opacity(isFeeOptionsEnabled ? 1 : 0.6)
    }
}

