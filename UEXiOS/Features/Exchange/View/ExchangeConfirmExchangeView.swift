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
    
    init(
        viewModel: ExchangeViewModel,
        showUexcBanner: Binding<Bool>,
        onConfirm: (() -> Void)? = nil
    ) {
        self.viewModel = viewModel
        self._showUexcBanner = showUexcBanner
        self.onConfirm = onConfirm
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if let fromCurrency = viewModel.selectedFromCurrency,
               let toCurrency = viewModel.selectedToCurrency,
               viewModel.exchangeRate != nil {
                let formattedFrom = viewModel.fromAmount.formattedDecimal()
                let formattedTo = viewModel.toAmount.formattedDecimal()
                amountRow(title: "Exchanged Amount:", value: "\(formattedFrom) \(fromCurrency.code)")
                amountRow(title: "Getting Amount:", value: "\(formattedTo) \(toCurrency.code)")
                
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
                        
                        if let feeCurrency = viewModel.feeCurrency {
                            feeOptionButton(title: feeCurrency.code, isSelected: viewModel.feeOtherCurrency) {
                                guard !viewModel.feeOtherCurrency else { return }
                                viewModel.feeOtherCurrency = true
                                showUexcBanner = true
                                Task {
                                    await viewModel.calculateRate()
                                }
                            }
                        }
                        
                        feeOptionButton(title: fromCurrency.code, isSelected: !viewModel.feeOtherCurrency) {
                            if viewModel.feeOtherCurrency {
                                viewModel.feeOtherCurrency = false
                                showUexcBanner = true
                                Task {
                                    await viewModel.calculateRate()
                                }
                            }
                        }
                    }
                    
                    dividerLine
                    
                    HStack {
                        Text("Total Fee")
                            .customFont(font: .robotoBold, size: .body)
                            .foregroundStyle(.primaryText)
                        
                        Spacer()
                        
                        Text(viewModel.totalFee)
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
            HStack(spacing: 6) {
                ZStack {
                    Circle()
                        .fill(isSelected ? Color.primaryGreen : Color.clear)
                        .frame(width: 14, height: 14)
                    
                    Circle()
                        .stroke(Color.primaryGreen, lineWidth: 2)
                        .frame(width: 14, height: 14)
                }
                
                Text(title)
                    .customFont(font: .robotoRegular, size: .body)
                    .foregroundStyle(.primaryText)
            }
        }
    }
    
    @ViewBuilder
    private var feeBannerView: some View {
        if let feeCurrency = viewModel.feeCurrency, feeCurrency.code == "UEXC", showUexcBanner {
            if viewModel.feeOtherCurrency {
                HStack(spacing: 10) {
                    Circle()
                        .fill(Color.primaryGreen.opacity(0.2))
                        .frame(width: 28, height: 28)
                        .overlay(
                            Text("C")
                                .customFont(font: .robotoBold, size: .footnote)
                                .foregroundStyle(.primaryGreen)
                        )
                    
                    Text("You need UEXC to pay the fee.")
                        .customFont(font: .robotoRegular, size: .footnote)
                        .foregroundStyle(.primaryText)
                    
                    Spacer()
                    
                    Button {
                        // TODO: Buy UEXC action
                    } label: {
                        HStack(spacing: 6) {
                            Text("Buy UEXC")
                                .customFont(font: .robotoBold, size: .footnote)
                            Image(.arrowForwardIc)
                                .renderingMode(.template)
                        }
                        .foregroundStyle(.primaryButtonText)
                        .padding(.vertical, 6)
                        .padding(.horizontal, 10)
                        .background(Color.primaryGreen.opacity(0.25))
                        .clipShape(Capsule())
                    }
                }
                .padding(.vertical, 10)
                .padding(.horizontal, 12)
                .background(Color.primaryGreen.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 12))
            } else {
                HStack(spacing: 10) {
                    Circle()
                        .fill(Color.primaryGreen.opacity(0.2))
                        .frame(width: 28, height: 28)
                        .overlay(
                            Text("C")
                                .customFont(font: .robotoBold, size: .footnote)
                                .foregroundStyle(.primaryGreen)
                        )
                    
                    Text("Pay fees in UEXC and save on exchange costs.")
                        .customFont(font: .robotoRegular, size: .footnote)
                        .foregroundStyle(.primaryText)
                    
                    Spacer()
                    
                    Button {
                        showUexcBanner = false
                    } label: {
                        Image(systemName: "xmark")
                            .foregroundStyle(.primaryText)
                            .font(.system(size: 12))
                    }
                }
                .padding(.vertical, 10)
                .padding(.horizontal, 12)
                .background(Color.primaryGreen.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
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
            showUexcBanner: $showUexcBanner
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
            await viewModel.calculateRate()
        }
    }
}

#Preview("Exchange Confirm") {
    ExchangeConfirmExchangePreviewWrapper()
}

