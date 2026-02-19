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
                let options = feeOptions(toCurrency: toCurrency)
                amountRow(title: "Exchanged Amount:", value: viewModel.exchangedAmountText)
                amountRow(title: "Getting Amount:", value: viewModel.gettingAmountText)
                
                FeeDetailsSectionView(
                    exchangeRateText: viewModel.formattedExchangeRate,
                    feeOptions: options,
                    totalFeeText: viewModel.totalFeeText,
                    isFeeOptionsEnabled: options.count > 1,
                    horizontalPadding: 10,
                    topPadding: 10
                )
                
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
                    HStack(spacing: 12) {
                        if viewModel.loadingState == .loading {
                            PrimaryButtonSpinner()
                        }
                        
                        Text("Confirm & Exchange")
                            .customFont(font: .robotoBold, size: .headline)
                    }
                    .padding(.vertical, 8)
                    .buttonStyle(.primary)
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
    
    private func feeOptions(toCurrency: ExchangeCurrency) -> [FeeOptionItem] {
        let toCode = toCurrency.code
        // When buying UEXC (toCode == "UEXC"), fee payment choice becomes meaningless (UEXC vs UEXC).
        // Show a single option to avoid duplicate chips.
        if let uexcCurrency = viewModel.uexcCurrency, uexcCurrency.code == toCode {
            return [
                FeeOptionItem(
                    id: "uexc",
                    title: uexcCurrency.code,
                    isSelected: true,
                    onSelect: { }
                )
            ]
        }
        
        var options: [FeeOptionItem] = []
        if let uexcCurrency = viewModel.uexcCurrency {
            options.append(
                FeeOptionItem(
                    id: "uexc",
                    title: uexcCurrency.code,
                    isSelected: viewModel.feeOtherCurrency,
                    onSelect: { viewModel.setFeeOtherCurrency(true) }
                )
            )
        }
        options.append(
            FeeOptionItem(
                id: "exchange",
                title: toCode,
                isSelected: !viewModel.feeOtherCurrency,
                onSelect: { viewModel.setFeeOtherCurrency(false) }
            )
        )
        return options
    }
    
    @ViewBuilder
    private var feeBannerView: some View {
        switch viewModel.feeBannerState {
        case .none:
            EmptyView()
        case .savings:
            if showUexcBanner {
                FeeBannerView(
                    text: "Pay fees in UEXC and save on exchange costs.",
                    imageURL: viewModel.uexcCurrency?.logoUrl,
                    currencyCode: viewModel.uexcCurrency?.code,
                    showsClose: true,
                    showsBuyButton: false,
                    onClose: { showUexcBanner = false }
                )
            }
        case .needUexc:
            FeeBannerView(
                text: "You need UEXC to pay the fee.",
                imageURL: viewModel.uexcCurrency?.logoUrl,
                currencyCode: viewModel.uexcCurrency?.code,
                showsClose: false,
                showsBuyButton: true,
                onBuy: onBuyUexc
            )
        case .partialUexc:
            FeeBannerView(
                text: "UEXC covers part of the fee.",
                imageURL: viewModel.uexcCurrency?.logoUrl,
                currencyCode: viewModel.uexcCurrency?.code,
                showsClose: false,
                showsBuyButton: true,
                onBuy: onBuyUexc
            )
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
//            viewModel.setExchangeRateForPreview(ExchangeRateResponse(
//                rate: "0.00001081",
//                rateWithoutCommission: nil,
//                convert: "0.00011891",
//                convertWithoutCommission: nil,
//                commission: "0.00000023",
//                rateUsd: "89282.87080221",
//                dogLimit: 10000,
//                fees: [
//                    ExchangeFee(id: 1, code: "UEXC", amount: "0.9"),
//                    ExchangeFee(id: 2, code: "USD", amount: "0.1")
//                ]
//            ))
        }
    }
}

#Preview("Exchange Confirm") {
    ExchangeConfirmExchangePreviewWrapper()
}

