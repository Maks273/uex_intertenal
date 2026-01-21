//
//  ExchangeCompleteView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 19.01.2026.
//

import SwiftUI

struct ExchangeCompleteView: View {
    @ObservedObject var viewModel: ExchangeViewModel
    
    let onExchangeAgain: (() -> Void)?
    
    init(viewModel: ExchangeViewModel, onExchangeAgain: (() -> Void)? = nil) {
        self.viewModel = viewModel
        self.onExchangeAgain = onExchangeAgain
    }
    
    var body: some View {
        VStack(alignment: .center, spacing: 16) {
            HStack(alignment: .center, spacing: 16) {
                Spacer()
                
                Image(.successIc)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 70, height: 65)
                
                VStack(alignment: .leading, spacing: 10) {
                    Text("SUCCESS!")
                        .customFont(font: .robotoBold, size: .title2)
                        .foregroundStyle(.primaryText)
                    
                    Text("Currency exchange has been completed successfully")
                        .customFont(font: .robotoRegular, size: .body)
                        .foregroundStyle(.primaryText)
                }
                .frame(maxWidth: .infinity, alignment: .center)
                Spacer()
            }
            .padding(.horizontal, 32)
            .frame(maxWidth: .infinity, alignment: .center)
            
            if let result = viewModel.exchangeResult {
                HStack(alignment: .center, spacing: 12) {
                    let formattedFrom = viewModel.fromAmount.formattedDecimal()
                    Text("\(formattedFrom) \(result.currencyFrom.code)")
                    Image(.exchangeIc)
                        .renderingMode(.template)
                        .resizable()
                        .frame(width: 16, height: 16)
                        .foregroundStyle(.primaryGreen)
                    let formattedConvert = result.convert.formattedDecimal()
                    Text("\(result.currencyTo.code) \(formattedConvert)")
                }
                .customFont(font: .robotoBold, size: .body)
                .foregroundStyle(.primaryGreen)
                .padding(.vertical, 15)
                .frame(maxWidth: .infinity)
                .background(Color.primaryGreen.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 10))
                
                if let newBalance = result.newBalance, !newBalance.isEmpty {
                    let formattedBalance = newBalance.formattedDecimal(
                        precision: result.currencyTo.decimal,
                        usesGroupingSeparator: true
                    )
                    HStack {
                        Spacer()
                        Text("New balance wallet")
                        
                        Text("\(result.currencyTo.code) \(formattedBalance)")
                        Spacer()
                    }
                    .customFont(font: .robotoBold, size: .body)
                    .foregroundStyle(.primaryText)
                    .padding(.vertical, 15)
                    .padding(.horizontal, 14)
                    .background(Color.white.opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }
            }
            
            HStack(spacing: 10) {
                Button {
                    viewModel.openExchangePDF()
                } label: {
                    Text("PDF")
                        .customFont(font: .robotoBold, size: .body)
                        .foregroundStyle(.primaryBlue)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                        .overlay(
                            RoundedRectangle(cornerRadius: 35)
                                .stroke(.primaryBlue, lineWidth: 1)
                        )
                }
                
                Button {
                    if let onExchangeAgain {
                        onExchangeAgain()
                    } else {
                        viewModel.exchangeAgain()
                    }
                } label: {
                    Text("Exchange Again")
                        .customFont(font: .robotoBold, size: .headline)
                        .padding(.vertical, 4)
                        .buttonStyle(.primary)
                }
            }
            .padding(.top, 14)

        }
        .padding(.top, 10)
    }
}

// MARK: - Preview
private struct ExchangeCompletePreviewWrapper: View {
    @StateObject private var viewModel = ExchangeViewModel(api: MockApiManager())
    @State private var didSetup = false
    
    var body: some View {
        ExchangeCompleteView(viewModel: viewModel)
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
                
                viewModel.nextStep()
                viewModel.nextStep()
            }
    }
}

#Preview("Exchange Complete") {
    ExchangeCompletePreviewWrapper()
}

