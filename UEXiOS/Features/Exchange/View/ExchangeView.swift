//
//  ExchangeView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 02.12.2025.
//

import SwiftUI

struct ExchangeView: View {
    // MARK: - Properties
    @StateObject private var viewModel: ExchangeViewModel
    @State private var showUexcBanner: Bool = true
    
    // MARK: - Initialization
    init(viewModel: ExchangeViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }
    
    var body: some View {
        VStack(alignment: .center, spacing: 20) {
            Text(viewModel.title)
                .customFont(font: .robotoBold, size: .title2)
                .foregroundStyle(.primaryText)
                .padding(.top, 20)
            
            StepsView(currentStep: viewModel.currentStep, maxStep: viewModel.maxSteps)
            
            PaddedScrollView(isFixedHeight: true, verticalPadding: 0, horizontalPadding: 0) {
                VStack(alignment: .center, spacing: 10) {
                    switch viewModel.currentStep {
                    case 1:
                        CreateExchangeOrderView(viewModel: viewModel)
                    case 2:
                        ConfirmExchangeView
                    case 3:
                        ExchangeCompleteView
                    default: EmptyView()
                    }
                    
                    Spacer()
                }
                .padding(.horizontal, 10)
            }
        }
        .task {
            await viewModel.loadCurrencies()
        }
        .alert("Error", isPresented: Binding(
            get: { viewModel.errorMessage != nil },
            set: { if !$0 { viewModel.errorMessage = nil } }
        )) {
            Button("OK") { }
        } message: {
            if let error = viewModel.errorMessage {
                Text(error)
            }
        }
    }

    // MARK: - Step Views
    var ConfirmExchangeView: some View {
        VStack(alignment: .leading, spacing: 30) {
            if let fromCurrency = viewModel.selectedFromCurrency,
               let toCurrency = viewModel.selectedToCurrency,
               let rate = viewModel.exchangeRate {
                HStack(alignment: .bottom, spacing: 10) {
                    VStack(alignment: .center, spacing: 5) {
                        Text("Exchanged Amount:")
                        
                        Text("\(viewModel.fromAmount) \(fromCurrency.code)")
                            .frame(maxWidth: .infinity, alignment: .center)
                            .padding(.vertical, 10)
                            .background(.white.opacity(0.1))
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                    .customFont(font: .robotoBold, size: .body)
                    .foregroundStyle(.primaryText)
                    
                    Image(.exchangeArrowsIc)
                        .renderingMode(.template)
                        .resizable()
                        .frame(width: 24, height: 24, alignment: .center)
                        .foregroundStyle(.primaryGreen)
                        .padding(.bottom, 6)
                    
                    VStack(alignment: .center, spacing: 5) {
                        Text("Getting Amount:")
                        
                        Text("\(viewModel.toAmount) \(toCurrency.code)")
                            .frame(maxWidth: .infinity, alignment: .center)
                            .padding(.vertical, 10)
                            .background(.white.opacity(0.1))
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                    .customFont(font: .robotoBold, size: .body)
                    .foregroundStyle(.primaryText)
                }
            
                VStack(alignment: .leading, spacing: 5) {
                    HStack(alignment: .center, spacing: 5) {
                        Text("Exchanged rate")
                            .customFont(font: .robotoBold, size: .body)
                        
                        Spacer()
                        
                        Text(viewModel.formattedExchangeRate)
                            .customFont()
                    }
                    
                    Rectangle()
                        .frame(height: 1)
                        .foregroundStyle(.primaryGreen.opacity(0.1))
                    
                    // Fee currency selection
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Fee currency")
                            .customFont(font: .robotoBold, size: .body)
                            .foregroundStyle(.primaryText)
                        
                        HStack(spacing: 20) {
                            if let feeCurrency = viewModel.feeCurrency {
                                Button {
                                    guard !viewModel.feeOtherCurrency else { return }
                                    viewModel.feeOtherCurrency = true
                                    showUexcBanner = false
                                    Task {
                                        await viewModel.calculateRate()
                                    }
                                } label: {
                                    HStack(spacing: 8) {
                                        ZStack {
                                            Circle()
                                                .fill(viewModel.feeOtherCurrency ? Color.primaryGreen : Color.clear)
                                                .frame(width: 16, height: 16)
                                            
                                            Circle()
                                                .stroke(Color.primaryGreen, lineWidth: 2)
                                                .frame(width: 16, height: 16)
                                        }
                                        
                                        Text(feeCurrency.code)
                                            .customFont(font: .robotoRegular, size: .body)
                                            .foregroundStyle(.primaryText)
                                    }
                                }
                            }
                            
                            Button {
                                if viewModel.feeOtherCurrency {
                                    viewModel.feeOtherCurrency = false
                                    showUexcBanner = true
                                    Task {
                                        await viewModel.calculateRate()
                                    }
                                }
                            } label: {
                                HStack(spacing: 8) {
                                    ZStack {
                                        Circle()
                                            .fill(!viewModel.feeOtherCurrency ? Color.primaryGreen : Color.clear)
                                            .frame(width: 16, height: 16)
                                        
                                        Circle()
                                            .stroke(Color.primaryGreen, lineWidth: 2)
                                            .frame(width: 16, height: 16)
                                    }
                                    
                                    Text(toCurrency.code)
                                        .customFont(font: .robotoRegular, size: .body)
                                        .foregroundStyle(.primaryText)
                                }
                            }
                        }
                    }
                    .padding(.vertical, 5)
                    
                    HStack(alignment: .center, spacing: 5) {
                        Text("Total fee")
                            .customFont(font: .robotoBold, size: .body)
                        
                        Spacer()
                        
                        Text(viewModel.totalFee)
                            .customFont()
                    }
                    .padding(.bottom, 5)
                    
                    // UEXC fee saving banner
                    if !viewModel.feeOtherCurrency, let feeCurrency = viewModel.feeCurrency, feeCurrency.code == "UEXC", showUexcBanner {
                        HStack(alignment: .center, spacing: 10) {
                            Circle()
                                .fill(Color.primaryGreen.opacity(0.2))
                                .frame(width: 24, height: 24)
                                .overlay(
                                    Text("C")
                                        .customFont(font: .robotoBold, size: .footnote)
                                        .foregroundStyle(.primaryGreen)
                                )
                            
                            Text("Pay fees in UEXC and save on exchange costs")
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
                        .padding(.horizontal, 15)
                        .background(Color.primaryGreen.opacity(0.1))
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .inset(by: 0.5)
                                .stroke(Color.primaryGreen, lineWidth: 1)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                        .padding(.bottom, 5)
                    }
                    
                    HStack(alignment: .center, spacing: 5) {
                        Text("Total")
                        
                        Spacer()
                        
                        Text(viewModel.totalAmount)
                    }
                    .padding(.all, 10)
                    .foregroundStyle(.primaryBlue)
                    .background(Color.white.opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }
                .foregroundStyle(.primaryText)
                .customFont(font: .robotoBold, size: .body)
            }
            
            HStack(alignment: .center, spacing: 5) {
                Button {
                    viewModel.previousStep()
                } label: {
                    HStack(spacing: 10) {
                        Image(.backSmallIc)
                        
                        Text("BACK")
                    }
                    .customFont(font: .robotoRegular, size: .footnote)
                    .foregroundStyle(.tertiaryText)
                    .padding(.vertical, 10)
                    .padding(.horizontal, 15)
                    .background(.white.opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: 25))
                }
                
                Spacer(minLength: 30)
                
                Button {
                    viewModel.nextStep()
                } label: {
                    if viewModel.isLoading {
                        ProgressView()
                            .buttonStyle(.primary)
                    } else {
                        Text("Confirm & Exchange")
                            .buttonStyle(.primary)
                    }
                }
                .disabled(viewModel.isLoading)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 30)
        .background(Image(.background3Ic).resizable())
        .clipShape(RoundedRectangle(cornerRadius: 35))
        .overlay {
            RoundedRectangle(cornerRadius: 35)
                .inset(by: 0.5)
                .stroke(.primaryGreen.opacity(0.1), lineWidth: 1)
        }
    }
    
    // MARK: - Helper Methods
    private func formatBalance(_ balance: String) -> String {
        if let value = Double(balance) {
            let formatter = NumberFormatter()
            formatter.numberStyle = .decimal
            formatter.maximumFractionDigits = 8
            formatter.minimumFractionDigits = 0
            return formatter.string(from: NSNumber(value: value)) ?? balance
        }
        return balance
    }
    
    var ExchangeCompleteView: some View {
        VStack(alignment: .center, spacing: 10) {
            HStack(alignment: .center, spacing: 30) {
                Spacer()
                
                Image(.successIc)
                
                VStack(alignment: .leading, spacing: 10) {
                    Text("SUCCESS!")
                        .customFont(font: .robotoBold, size: .title2)
                    
                    Text("Currency exchange has been completed successfully")
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .multilineTextAlignment(.leading)
                }
                .foregroundStyle(.primaryText)
                
                Spacer()
            }
            .padding(.bottom, 10)
            
            if let result = viewModel.exchangeResult {
                HStack(alignment: .center, spacing: 15) {
                    Spacer()
                    
                    Text("\(result.amount) \(result.fromCurrency.code)")
                    
                    Image(.exchangeArrowsIc)
                        .renderingMode(.template)
                        .resizable()
                        .frame(width: 20, height: 20, alignment: .center)
                        .foregroundStyle(.primaryGreen)
                    
                    Text("\(result.convertedAmount) \(result.toCurrency.code)")
                    
                    Spacer()
                }
                .customFont(font: .robotoBold, size: .body)
                .foregroundStyle(.primaryGreen)
                .padding(.vertical, 15)
                .background(Color.primaryGreen.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 10))
                
                if let balance = result.toCurrency.balance, !balance.isEmpty {
                    let formattedBalance = formatBalance(balance)
                    Text("New balance wallet \(formattedBalance) \(result.toCurrency.code)")
                        .frame(maxWidth: .infinity, alignment: .center)
                        .customFont(font: .robotoBold, size: .body)
                        .foregroundStyle(.primaryText)
                        .padding(.vertical, 15)
                        .background(Color.white.opacity(0.1))
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                }
            }
            
            Button {
                viewModel.exchangeAgain()
            } label: {
                Text("Exchange Again")
                    .buttonStyle(.primary)
            }
            .padding(.top, 20)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 30)
        .background(Image(.background3Ic).resizable())
        .clipShape(RoundedRectangle(cornerRadius: 35))
        .overlay {
            RoundedRectangle(cornerRadius: 35)
                .inset(by: 0.5)
                .stroke(.primaryGreen.opacity(0.1), lineWidth: 1)
        }
    }
}

// MARK: - Preview
#Preview {
    ExchangeView(viewModel: ExchangeViewModel(api: MockApiManager()))
}

// MARK: - StepsView
struct StepsView: View {
    let currentStep: Int
    let maxStep: Int
    
    var body: some View {
        HStack(alignment: .center, spacing: 10) {
            ForEach(1...maxStep, id: \.self) { step in
                Text(currentStep == step ? "STEP \(step)" : "\(step)")
                    .customFont(font: .robotoBold, size: .title2)
                    .foregroundStyle(currentStep == step ? .primaryBlue : .tertiaryText)
                    .padding(.vertical, 5)
                    .padding(.horizontal, currentStep == step ? 30 : 14)
                    .background(currentStep == step ? .white.opacity(0.1) : .clear)
                    .clipShape(RoundedRectangle(cornerRadius: currentStep == step ? 55 : 0))
                    .overlay {
                        Circle()
                            .inset(by: 0.5)
                            .stroke(.primaryGreen.opacity(0.1), lineWidth: currentStep == step ? 0 : 1)
                    }
            }
        }
        .padding(.all, 5)
        .background(Color.primaryBackground)
        .clipShape(RoundedRectangle(cornerRadius: 55))
        .overlay {
            RoundedRectangle(cornerRadius: 55)
                .inset(by: 0.5)
                .stroke(.primaryGreen.opacity(0.1), lineWidth: 1)
        }
    }
}
