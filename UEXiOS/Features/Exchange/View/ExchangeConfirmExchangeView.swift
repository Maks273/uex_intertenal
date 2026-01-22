//
//  ExchangeConfirmExchangeView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 19.01.2026.
//

import SwiftUI

struct ExchangeConfirmExchangeView: View {
    @ObservedObject var viewModel: ExchangeViewModel
    @Binding var showUexcBanner: Bool
    let onConfirm: (() -> Void)?
    let onBuyUexc: (() -> Void)?
    
    init(
        viewModel: ExchangeViewModel,
        showUexcBanner: Binding<Bool>,
        onConfirm: (() -> Void)? = nil,
        onBuyUexc: (() -> Void)? = nil
    ) {
        self.viewModel = viewModel
        self._showUexcBanner = showUexcBanner
        self.onConfirm = onConfirm
        self.onBuyUexc = onBuyUexc
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if let fromCurrency = viewModel.selectedFromCurrency,
               let toCurrency = viewModel.selectedToCurrency,
               viewModel.exchangeRate != nil {
                amountRow(title: "Exchanged Amount:", value: viewModel.exchangedAmountText)
                amountRow(title: "Getting Amount:", value: viewModel.gettingAmountText)
                
                VStack(alignment: .leading, spacing: 10) {
                    HStack(spacing: 8) {
                        Text("Exchange rate")
                            .customFont(font: .robotoBold, size: .body)
                        
                        Spacer()
                        
                        Text(viewModel.formattedExchangeRate)
                            .customFont()
                    }
                    .foregroundStyle(.primaryText)
                    
                    dividerLine
                    
                    HStack(spacing: 12) {
                        Text("Fee payment")
                            .customFont(font: .robotoBold, size: .body)
                            .foregroundStyle(.primaryText)
                        
                        Spacer()
                        
                        if let uexcCurrency = viewModel.uexcCurrency {
                            feeOptionButton(title: uexcCurrency.code, isSelected: viewModel.feeOtherCurrency) {
                                viewModel.setFeeOtherCurrency(true)
                            }
                        }
                        
                        feeOptionButton(title: toCurrency.code, isSelected: !viewModel.feeOtherCurrency) {
                            viewModel.setFeeOtherCurrency(false)
                        }
                    }
                    
                    dividerLine
                    
                    HStack {
                        Text("Total Fee")
                            .customFont(font: .robotoBold, size: .body)
                            .foregroundStyle(.primaryText)
                        
                        Spacer()
                        
                        Text(viewModel.totalFeeText)
                            .customFont()
                            .foregroundStyle(.primaryText)
                    }
                }
                .padding(.horizontal, 10)
                .padding(.top, 10)
                
                dividerLine
                
                feeBannerView
                
                HStack {
                    Text("Total")
                        .customFont(font: .robotoBold, size: .body)
                        .foregroundStyle(.primaryText)
                    
                    Spacer()
                    
                    Text(viewModel.totalAmount)
                        .customFont(font: .robotoBold, size: .body)
                        .foregroundStyle(.primaryText)
                }
                .padding(.vertical, 10)
                .padding(.horizontal, 12)
                .background(Color.white.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 10))
                
                Button {
                    if let onConfirm {
                        onConfirm()
                    } else {
                        viewModel.nextStep()
                    }
                } label: {
                    if viewModel.loadingState == .loading {
                        TwoCircleSpinner(size: 18, lineWidth: 2, bgColor: .white.opacity(0.2), highlightColor: .white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                            .buttonStyle(.primary)
                    } else {
                        Text("Confirm & Exchange")
                            .customFont(font: .robotoBold, size: .headline)
                            .padding(.vertical, 8)
                            .buttonStyle(.primary)
                    }
                }
                .disabled(viewModel.loadingState == .loading)
                .padding(.top, 12)
            }
        }
        .onAppear {
        }
    }
    
    private var dividerLine: some View {
        Rectangle()
            .frame(height: 1)
            .foregroundStyle(Color.white.opacity(0.1))
    }
    
    private func amountRow(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .customFont(font: .robotoBold, size: .body)
                .foregroundStyle(.primaryText)
            
            HStack {
                Text(value)
                    .customFont(font: .robotoBold, size: .body)
                    .foregroundStyle(.primaryText)
                Spacer()
            }
            .padding(.vertical, 17)
            .padding(.horizontal, 20)
            .background(Color.white.opacity(0.1))
            .clipShape(RoundedRectangle(cornerRadius: 10))
        }
    }
    
    private func feeOptionButton(title: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button {
            action()
        } label: {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(Color.white.opacity(0.08))
                        .frame(width: 23, height: 23)
                    
                    Circle()
                        .stroke(isSelected ? Color.primaryBlue : Color.white.opacity(0.45), lineWidth: 2)
                        .frame(width: 12, height: 12)
                    
                    if isSelected {
                        Circle()
                            .fill(Color.primaryBlue)
                            .frame(width: 6, height: 6)
                    }
                }
                
                Text(title)
                    .customFont(font: .robotoBold, size: .headline)
                    .foregroundStyle(.primaryText)
                    .underline(false)
            }
            .padding(.vertical, 6)
            .padding(.horizontal, 8)
            .background(isSelected ? Color.white.opacity(0.12) : Color.clear)
            .clipShape(Capsule())
            .overlay(
                Capsule()
                    .stroke(Color.white.opacity(isSelected ? 0.2 : 0.0), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
    
    @ViewBuilder
    private var feeBannerView: some View {
        switch viewModel.feeBannerState {
        case .none:
            EmptyView()
        case .savings:
            if showUexcBanner {
                feeBanner(
                    text: "Pay fees in UEXC and save on exchange costs.",
                    showsClose: true,
                    showsBuyButton: false
                )
            }
        case .needUexc:
            feeBanner(
                text: "You need UEXC to pay the fee.",
                showsClose: false,
                showsBuyButton: true
            )
        case .partialUexc:
            feeBanner(
                text: "UEXC covers part of the fee.",
                showsClose: false,
                showsBuyButton: true
            )
        }
    }

    private func feeBanner(text: String, showsClose: Bool, showsBuyButton: Bool) -> some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(Color.primaryGreen.opacity(0.12))
                    .frame(width: 30, height: 30)

                if let uexc = viewModel.uexcCurrency {
                    RemoteImageView(imageUrl: uexc.logoUrl, currencyCode: uexc.code)
                        .frame(width: 28, height: 28)
                        .clipShape(Circle())
                }
            }

            VStack(alignment: .leading, spacing: 6) {
                Text(text)
                    .customFont(font: .robotoRegular, size: .footnote)
                    .foregroundStyle(.primaryText)

                if showsBuyButton {
                    Button {
                        onBuyUexc?()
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

            Spacer()

            if showsClose {
                Button {
                    showUexcBanner = false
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

// MARK: - Preview
private struct ExchangeConfirmExchangePreviewWrapper: View {
    @StateObject private var viewModel = ExchangeViewModel(api: MockApiManager())
    @State private var showUexcBanner = true
    @State private var didSetup = false
    
    var body: some View {
        ExchangeConfirmExchangeView(
            viewModel: viewModel,
            showUexcBanner: $showUexcBanner,
            onBuyUexc: { }
        )
        .task {
            guard !didSetup else { return }
            didSetup = true
            
            await viewModel.loadCurrencies()
            guard let fromCurrency = viewModel.availableCurrencies.first(where: { $0.code == "USD" }) ?? viewModel.availableCurrencies.first,
                  let toCurrency = viewModel.availableCurrencies.first(where: { $0.code == "BTC" }) ?? viewModel.availableCurrencies.dropFirst().first
            else {
                return
            }
            
            viewModel.selectFromCurrency(fromCurrency)
            viewModel.selectToCurrency(toCurrency)
            viewModel.fromAmount = "1"
            viewModel.feeOtherCurrency = true
            viewModel.showUexcBanner = true
            viewModel.setExchangeRateForPreview(ExchangeRateResponse(
                rate: "0.00001081",
                rateWithoutCommission: nil,
                convert: "0.00011891",
                convertWithoutCommission: nil,
                commission: "0.00000023",
                rateUsd: "89282.87080221",
                dogLimit: 10000,
                fees: [
                    ExchangeFee(id: 1, code: "UEXC", amount: "0.9"),
                    ExchangeFee(id: 2, code: "USD", amount: "0.1")
                ]
            ))
        }
    }
}

#Preview("Exchange Confirm") {
    ExchangeConfirmExchangePreviewWrapper()
}

