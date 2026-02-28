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

    /// Same fee banner flow as Exchange. Pass .none to hide.
    var feeBannerState: FeeBannerState = .none
    @Binding var showUexcBanner: Bool
    var uexcImageURL: URL?
    var uexcCurrencyCode: String?
    var onBuyUexc: (() -> Void)?

    init(
        exchangeRateText: String?,
        feeOptions: [FeeOptionItem],
        totalFeeText: String,
        exchangeRateLabel: String = "Exchange rate",
        feePaymentLabel: String = "Fee payment",
        totalFeeLabel: String = "Total Fee",
        isFeeOptionsEnabled: Bool = true,
        horizontalPadding: CGFloat = 0,
        topPadding: CGFloat = 0,
        feeBannerState: FeeBannerState = .none,
        showUexcBanner: Binding<Bool> = .constant(true),
        uexcImageURL: URL? = nil,
        uexcCurrencyCode: String? = "UEXC",
        onBuyUexc: (() -> Void)? = nil
    ) {
        self.exchangeRateText = exchangeRateText
        self.feeOptions = feeOptions
        self.totalFeeText = totalFeeText
        self.exchangeRateLabel = exchangeRateLabel
        self.feePaymentLabel = feePaymentLabel
        self.totalFeeLabel = totalFeeLabel
        self.isFeeOptionsEnabled = isFeeOptionsEnabled
        self.horizontalPadding = horizontalPadding
        self.topPadding = topPadding
        self.feeBannerState = feeBannerState
        self._showUexcBanner = showUexcBanner
        self.uexcImageURL = uexcImageURL
        self.uexcCurrencyCode = uexcCurrencyCode
        self.onBuyUexc = onBuyUexc
    }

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

            feeBannerContent
                .padding(.horizontal, -10)
        }
        .padding(.horizontal, horizontalPadding)
        .padding(.top, topPadding)
    }

    @ViewBuilder
    private var feeBannerContent: some View {
        switch feeBannerState {
        case .none:
            EmptyView()
        case .savings:
            EmptyView()
            /*
            if showUexcBanner {
                FeeBannerView(
                    text: "Pay fees in UEXC and save on exchange costs.",
                    imageURL: uexcImageURL,
                    currencyCode: uexcCurrencyCode,
                    showsClose: true,
                    showsBuyButton: false,
                    onClose: { showUexcBanner = false }
                )
            }
             */
        case .needUexc:
            EmptyView()
            /*
            FeeBannerView(
                text: "You need UEXC to pay the fee.",
                imageURL: uexcImageURL,
                currencyCode: uexcCurrencyCode,
                showsClose: false,
                showsBuyButton: true,
                onBuy: onBuyUexc
            )
             */
        case .partialUexc:
            EmptyView()
            /*
            FeeBannerView(
                text: "UEXC covers part of the fee.",
                imageURL: uexcImageURL,
                currencyCode: uexcCurrencyCode,
                showsClose: false,
                showsBuyButton: true,
                onBuy: onBuyUexc
            )
             */
        }
    }
    
    private var dividerLine: some View {
        Rectangle()
            .frame(height: 1)
            .foregroundStyle(Color.primaryGreenBorder)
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
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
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

