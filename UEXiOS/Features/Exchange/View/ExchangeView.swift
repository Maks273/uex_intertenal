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
    @State private var showRatingOverlay: Bool = false
    @State private var rating: Int = 0
    @State private var ratingNote: String = ""
    private let feedbackType: Int = 2
    
    // MARK: - Initialization
    init(viewModel: ExchangeViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }
    
    var body: some View {
        VStack(alignment: .center, spacing: 15) {
            headerView
            
            PaddedScrollView(isFixedHeight: true, verticalPadding: 0, horizontalPadding: 0) {
                VStack(alignment: .center, spacing: 10) {
                    switch viewModel.currentStep {
                    case 1:
                        CreateExchangeOrderView(viewModel: viewModel)
                    case 2:
                        confirmExchangeView
                    case 3:
                        exchangeCompleteView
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
        .onAppear {
            NotificationCenter.default.post(name: .hideTabBar, object: nil)
            NotificationCenter.default.post(name: .hideTopBar, object: nil)
        }
        .onDisappear {
            NotificationCenter.default.post(name: .showTabBar, object: nil)
            NotificationCenter.default.post(name: .showTopBar, object: nil)
        }
        .onChange(of: viewModel.currentStep) { _ in
            if viewModel.currentStep == 3 {
                Task {
                    let alreadySubmitted = await viewModel.checkFeedback(type: feedbackType)
                    showRatingOverlay = !alreadySubmitted
                }
            } else if viewModel.currentStep == 1 {
                showRatingOverlay = false
                rating = 0
                ratingNote = ""
            }
        }
        .onChange(of: showRatingOverlay) { _ in
            updateChromeVisibility()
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
        .fullScreenCover(isPresented: $showRatingOverlay) {
            ExchangeRatingOverlay(
                isPresented: $showRatingOverlay,
                rating: $rating,
                note: $ratingNote,
                onSubmit: { value, note in
                    let description = note.isEmpty ? nil : note
                    return await viewModel.submitFeedback(rating: value, type: feedbackType, description: description)
                }
            )
        }
        .alert("Error", isPresented: $viewModel.showPDFErrorAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(viewModel.pdfErrorMessage ?? "Failed to download PDF. Please try again.")
        }
    }

    // MARK: - Step Views
    var confirmExchangeView: some View {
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
                            .customFont(font: .robotoBold, sizeValue: 14)
                        
                        Spacer()
                        
                        Text(viewModel.formattedExchangeRate)
                            .customFont()
                    }
                    .foregroundStyle(.primaryText)
                    
                    dividerLine
                    
                    HStack(spacing: 12) {
                        Text("Fee payment")
                            .customFont(font: .robotoBold, sizeValue: 14)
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
                            .customFont(font: .robotoBold, sizeValue: 14)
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
                        .customFont(font: .robotoBold, sizeValue: 14)
                        .foregroundStyle(.primaryText)
                    
                    Spacer()
                    
                    Text(viewModel.totalAmount)
                        .customFont(font: .robotoBold, sizeValue: 14)
                        .foregroundStyle(.primaryText)
                }
                .padding(.vertical, 12)
                .padding(.horizontal, 12)
                .background(Color.white.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 10))
                
                Button {
                    viewModel.nextStep()
                } label: {
                    if viewModel.isLoading {
                        ProgressView()
                            .buttonStyle(.primary)
                    } else {
                        Text("Confirm & Exchange")
                            .customFont(font: .robotoBold, sizeValue: 16)
                            .padding(.vertical, 8)
                            .buttonStyle(.primary)
                    }
                }
                .disabled(viewModel.isLoading)
                .padding(.top, 12)
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 6)
    }
    
    var exchangeCompleteView: some View {
        VStack(alignment: .center, spacing: 16) {
            HStack(alignment: .center, spacing: 16) {
                Image(.successIc)
                
                VStack(alignment: .leading, spacing: 6) {
                    Text("SUCCESS!")
                        .customFont(font: .robotoBold, size: .title2)
                        .foregroundStyle(.primaryText)
                    
                    Text("Currency exchange has been completed successfully")
                        .customFont(font: .robotoRegular, size: .body)
                        .foregroundStyle(.primaryText)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            
            if let result = viewModel.exchangeResult {
                HStack(alignment: .center, spacing: 12) {
                    let formattedFrom = viewModel.fromAmount.formattedDecimal(precision: result.currencyFrom.decimal)
                    Text("\(formattedFrom) \(result.currencyFrom.code)")
                    Image(.exchangeArrowsIc)
                        .renderingMode(.template)
                        .resizable()
                        .frame(width: 16, height: 16)
                        .foregroundStyle(.primaryGreen)
                    let formattedConvert = result.convert.formattedDecimal(precision: result.currencyTo.decimal)
                    Text("\(result.currencyTo.code) \(formattedConvert)")
                }
                .customFont(font: .robotoBold, size: .body)
                .foregroundStyle(.primaryGreen)
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity)
                .background(Color.primaryGreen.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 10))
                
                if let newBalance = result.newBalance, !newBalance.isEmpty {
                    let formattedBalance = newBalance.formattedDecimal(
                        precision: result.currencyTo.decimal,
                        usesGroupingSeparator: true
                    )
                    HStack {
                        Text("New balance wallet")
                        Spacer()
                        Text("\(result.currencyTo.code) \(formattedBalance)")
                    }
                    .customFont(font: .robotoBold, size: .body)
                    .foregroundStyle(.primaryText)
                    .padding(.vertical, 12)
                    .padding(.horizontal, 14)
                    .background(Color.white.opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }
            }
            
            HStack(spacing: 12) {
                Button {
                    viewModel.openExchangePDF()
                } label: {
                    Text("PDF")
                        .customFont(font: .robotoBold, size: .body)
                        .foregroundStyle(.primaryBlue)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .overlay(
                            RoundedRectangle(cornerRadius: 35)
                                .stroke(.primaryBlue, lineWidth: 1)
                        )
                }
                
                Button {
                    viewModel.exchangeAgain()
                } label: {
                    Text("Exchange Again")
                        .buttonStyle(.primary)
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 10)
    }

    private var headerView: some View {
        HStack(spacing: 12) {
            Button {
                if viewModel.currentStep == 3 {
                    viewModel.exchangeAgain()
                } else if viewModel.currentStep > 1 {
                    viewModel.previousStep()
                } else {
                    NotificationCenter.default.post(name: .navigateToDashboard, object: nil)
                }
            } label: {
                Image(.backSmallIc)
                    .resizable()
                    .scaledToFill()
                    .foregroundStyle(.primaryText)
                    .frame(width: 8, height: 14)
                    .padding(16)
                    .background(.white.opacity(0.1))
                    .clipShape(Circle())
            }
            
            Spacer()
            
            Text(viewModel.title)
                .customFont(font: .robotoBold, sizeValue: 20)
                .foregroundStyle(.primaryText)
            
            Spacer()
            
            Color.clear
                .frame(width: 40, height: 40)
        }
        .padding(.horizontal, 20)
    }

    private func updateChromeVisibility() {
        if showRatingOverlay {
            NotificationCenter.default.post(name: .hideTabBar, object: nil)
            NotificationCenter.default.post(name: .hideTopBar, object: nil)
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
                .customFont(font: .robotoBold, sizeValue: 14)
                .foregroundStyle(.primaryText)
            
            HStack {
                Text(value)
                    .customFont(font: .robotoBold, sizeValue: 14)
                    .foregroundStyle(.primaryText)
                Spacer()
            }
            .padding(.vertical, 15)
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
private struct ExchangeViewPreviewWrapper: View {
    let step: Int
    @StateObject private var viewModel = ExchangeViewModel(api: MockApiManager())
    @State private var didSetup = false
    
    var body: some View {
        ExchangeView(viewModel: viewModel)
            .task {
                guard !didSetup else { return }
                didSetup = true
                
                await viewModel.loadCurrencies()
                
                guard step > 1,
                      let fromCurrency = viewModel.availableCurrencies.first(where: { $0.code == "USD" }) ?? viewModel.availableCurrencies.first,
                      let toCurrency = viewModel.availableCurrencies.first(where: { $0.code == "BTC" }) ?? viewModel.availableCurrencies.dropFirst().first
                else {
                    return
                }
                
                viewModel.selectFromCurrency(fromCurrency)
                viewModel.selectToCurrency(toCurrency)
                viewModel.fromAmount = "1"
                await viewModel.calculateRate()
                
                viewModel.nextStep()
                if step >= 3 {
                    viewModel.nextStep()
                }
            }
    }
}

#Preview("Exchange Step 1") {
    ExchangeViewPreviewWrapper(step: 1)
}

#Preview("Exchange Step 2") {
    ExchangeViewPreviewWrapper(step: 2)
}

#Preview("Exchange Step 3") {
    ExchangeViewPreviewWrapper(step: 3)
}
