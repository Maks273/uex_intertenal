//
//  DashboardView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 27.11.2025.
//

import SwiftUI

struct DashboardView: View {
    @StateObject private var viewModel: DashboardViewModel
    @StateObject private var exchangeViewModel: ExchangeViewModel
    @Binding private var activeActionSheet: DepositWithdrawActionSheet?
    @State private var showUexcBanner: Bool = true
    @State private var showRatingOverlay: Bool = false
    @State private var rating: Int = 0
    @State private var ratingNote: String = ""
    private let feedbackType: Int = 2
    
    init(
        viewModel: DashboardViewModel,
        activeActionSheet: Binding<DepositWithdrawActionSheet?> = .constant(nil)
    ) {
        _viewModel = StateObject(wrappedValue: viewModel)
        _exchangeViewModel = StateObject(wrappedValue: ExchangeViewModel(api: viewModel.api))
        _activeActionSheet = activeActionSheet
    }
    
    var body: some View {
        VStack(alignment: .center, spacing: 0) {
            if exchangeViewModel.currentStep > 1 {
                exchangeHeaderView
            } else {
                headerSection
            }
            
            ZStack(alignment: .bottom) {
                PaddedScrollView(isFixedHeight: true, verticalPadding: 15, horizontalPadding: 15) {
                    VStack(alignment: .center, spacing: 35) {
                        switch exchangeViewModel.currentStep {
                        case 1:
                            CreateExchangeOrderView(viewModel: exchangeViewModel)
                        case 2:
                            confirmExchangeView
                        case 3:
                            exchangeCompleteView
                        default:
                            EmptyView()
                        }
                        Spacer()
                    }
                    .padding(.bottom, 90)
                }
                
                if exchangeViewModel.currentStep == 1 {
                    depositWithdrawSection
                }
            }
        }
        .task {
            await exchangeViewModel.loadCurrencies()
        }
        .onChange(of: exchangeViewModel.currentStep) { _ in
            updateChromeVisibility()
            if exchangeViewModel.currentStep == 3 {
                Task {
                    let alreadySubmitted = await exchangeViewModel.checkFeedback(type: feedbackType)
                    showRatingOverlay = !alreadySubmitted
                }
            } else if exchangeViewModel.currentStep == 1 {
                showRatingOverlay = false
                rating = 0
                ratingNote = ""
            }
        }
        .onChange(of: showRatingOverlay) { _ in
            updateChromeVisibility()
        }
        .alert("Error", isPresented: Binding(
            get: { exchangeViewModel.errorMessage != nil },
            set: { if !$0 { exchangeViewModel.errorMessage = nil } }
        )) {
            Button("OK") { }
        } message: {
            if let error = exchangeViewModel.errorMessage {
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
                    return await exchangeViewModel.submitFeedback(rating: value, type: feedbackType, description: description)
                }
            )
        }
        .alert("Error", isPresented: $exchangeViewModel.showPDFErrorAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(exchangeViewModel.pdfErrorMessage ?? "Failed to download PDF. Please try again.")
        }
    }
    
    private var headerSection: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 6) {
                    Button {
                        // TODO: handle total balance tap
                    } label: {
                        HStack(spacing: 6) {
                            Text("Total Balance")
                                .customFont(font: .robotoBold, size: .headline)
                                .foregroundStyle(.primaryText)
                            
                            Image(.dropdownDownArrowIc)
                                .renderingMode(.template)
                                .foregroundStyle(.primaryText)
                        }
                    }
                    .buttonStyle(PlainButtonStyle())
                    
                    Spacer()
                    
                    HStack(spacing: 12) {
                        Spacer()
                        
                        Button {
                            //TODO: need to add action
                        } label: {
                            Image(.eyeClosedIc)
                        }
                       
                        Spacer()
                        
                        Button {
                            //TODO: need to add action
                        } label: {
                            Image(.enlarge)
                        }
                        .foregroundStyle(.primaryText)
                    }
                }
                HStack {
                    Text("$23,540.00")
                        .customFont(font: .robotoBold, size: .title2)
                        .foregroundStyle(.primaryText)
                    Spacer()
                    
                    Image(.chartMockIc)
                        .resizable()
                        .frame(width: 64, height: 46)
                }
                
                Button {
                    // TODO: handle on-hold tap
                } label: {
                    HStack(spacing: 6) {
                        Text("On hold: $1,240.50 · 2 reasons")
                            .customFont()
                            .foregroundStyle(.tertiaryText)
                            .lineLimit(1)
                            .minimumScaleFactor(0.9)
                        
                        Image(.arrowForwardIc)
                            .renderingMode(.template)
                            .foregroundStyle(.tertiaryText)
                    }
                }
                .buttonStyle(PlainButtonStyle())
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            
            
           
        }
        .padding(.horizontal, 38)
        .padding(.top, 20)
        .frame(height: 115, alignment: .topLeading)
    }
    
    private var depositWithdrawSection: some View {
        HStack(alignment: .center, spacing: 14) {
            actionButton(title: "Deposit", icon: Image(.arrowLeftdownWhiteIc)) {
                withAnimation(.easeInOut) {
                    activeActionSheet = .deposit
                }
            }
            actionButton(title: "Withdraw", icon: Image(.withdrawDashboardIc)) {
                withAnimation(.easeInOut) {
                    activeActionSheet = .withdraw
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 28)
        .padding(.bottom, TabBarView.height + 10)
    }
    
    private func actionButton(title: String, icon: Image, action: @escaping () -> Void) -> some View {
        Button {
            action()
        } label: {
            HStack(alignment: .center, spacing: 5) {
                icon
                    .resizable()
                    .frame(width: 20, height: 20)
                
                
                Text(title)
                    .customFont(font: .robotoBold, sizeValue: 16)
            }
            .foregroundStyle(.primaryText)
            .frame(maxWidth: .infinity)
            .frame(height: 40)
            .background(.white.opacity(0.12))
            .clipShape(Capsule())
        }
    }

    private var exchangeHeaderView: some View {
        HStack(spacing: 12) {
            Button {
                if exchangeViewModel.currentStep > 1 {
                    exchangeViewModel.previousStep()
                }
            } label: {
                Image(.backSmallIc)
                    .renderingMode(.template)
                    .foregroundStyle(.primaryText)
                    .frame(width: 40, height: 40)
                    .background(.white.opacity(0.1))
                    .clipShape(Circle())
            }
            .disabled(exchangeViewModel.currentStep == 1)
            .opacity(exchangeViewModel.currentStep == 1 ? 0.4 : 1)
            
            Spacer()
            
            Text(exchangeViewModel.title)
                .customFont(font: .robotoBold, size: .headline)
                .foregroundStyle(.primaryText)
            
            Spacer()
            
            Color.clear
                .frame(width: 40, height: 40)
        }
        .padding(.horizontal, 20)
        .padding(.top, 12)
    }

    private func updateChromeVisibility() {
        if exchangeViewModel.currentStep > 1 || showRatingOverlay {
            NotificationCenter.default.post(name: .hideTabBar, object: nil)
            NotificationCenter.default.post(name: .hideTopBar, object: nil)
        } else {
            NotificationCenter.default.post(name: .showTabBar, object: nil)
            NotificationCenter.default.post(name: .showTopBar, object: nil)
        }
    }

    private var confirmExchangeView: some View {
        VStack(alignment: .leading, spacing: 16) {
            if let fromCurrency = exchangeViewModel.selectedFromCurrency,
               let toCurrency = exchangeViewModel.selectedToCurrency,
               exchangeViewModel.exchangeRate != nil {
                amountRow(title: "Exchanged Amount:", value: "\(exchangeViewModel.fromAmount) \(fromCurrency.code)")
                amountRow(title: "Getting Amount:", value: "\(exchangeViewModel.toAmount) \(toCurrency.code)")
                
                HStack(spacing: 8) {
                    Text("Exchange rate")
                        .customFont(font: .robotoBold, size: .body)
                    
                    Spacer()
                    
                    Text(exchangeViewModel.formattedExchangeRate)
                        .customFont()
                }
                .foregroundStyle(.primaryText)
                
                HStack(spacing: 12) {
                    Text("Fee payment")
                        .customFont(font: .robotoBold, size: .body)
                        .foregroundStyle(.primaryText)
                    
                    Spacer()
                    
                    if let feeCurrency = exchangeViewModel.feeCurrency {
                        feeOptionButton(title: feeCurrency.code, isSelected: exchangeViewModel.feeOtherCurrency) {
                            guard !exchangeViewModel.feeOtherCurrency else { return }
                            exchangeViewModel.feeOtherCurrency = true
                            showUexcBanner = true
                            Task {
                                await exchangeViewModel.calculateRate()
                            }
                        }
                    }
                    
                    feeOptionButton(title: fromCurrency.code, isSelected: !exchangeViewModel.feeOtherCurrency) {
                        if exchangeViewModel.feeOtherCurrency {
                            exchangeViewModel.feeOtherCurrency = false
                            showUexcBanner = true
                            Task {
                                await exchangeViewModel.calculateRate()
                            }
                        }
                    }
                }
                
                HStack {
                    Text("Total Fee")
                        .customFont(font: .robotoBold, size: .body)
                        .foregroundStyle(.primaryText)
                    
                    Spacer()
                    
                    Text(exchangeViewModel.totalFee)
                        .customFont()
                        .foregroundStyle(.primaryText)
                }
                
                feeBannerView
                
                HStack {
                    Text("Total")
                        .customFont(font: .robotoBold, size: .body)
                        .foregroundStyle(.primaryText)
                    
                    Spacer()
                    
                    Text(exchangeViewModel.totalAmount)
                        .customFont()
                        .foregroundStyle(.primaryText)
                }
                .padding(.vertical, 10)
                .padding(.horizontal, 14)
                .background(Color.white.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 10))
                
                Button {
                    exchangeViewModel.nextStep()
                } label: {
                    if exchangeViewModel.isLoading {
                        ProgressView()
                            .buttonStyle(.primary)
                    } else {
                        Text("Confirm & Exchange")
                            .buttonStyle(.primary)
                    }
                }
                .disabled(exchangeViewModel.isLoading)
                .padding(.top, 25)
                .frame(height: 50)
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 10)
    }

    private var exchangeCompleteView: some View {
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
            
            if let result = exchangeViewModel.exchangeResult {
                HStack(alignment: .center, spacing: 12) {
                    Text("\(exchangeViewModel.fromAmount) \(result.currencyFrom.code)")
                    Image(.exchangeArrowsIc)
                        .renderingMode(.template)
                        .resizable()
                        .frame(width: 16, height: 16)
                        .foregroundStyle(.primaryGreen)
                    Text("\(result.currencyTo.code) \(result.convert)")
                }
                .customFont(font: .robotoBold, size: .body)
                .foregroundStyle(.primaryGreen)
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity)
                .background(Color.primaryGreen.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 10))
                
                if let newBalance = result.newBalance, !newBalance.isEmpty {
                    let formattedBalance = formatBalance(newBalance)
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
                    exchangeViewModel.openExchangePDF()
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
                    exchangeViewModel.exchangeAgain()
                } label: {
                    Text("Exchange Again")
                        .buttonStyle(.primary)
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 10)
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
            .padding(.vertical, 10)
            .padding(.horizontal, 14)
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
        if let feeCurrency = exchangeViewModel.feeCurrency, feeCurrency.code == "UEXC", showUexcBanner {
            if exchangeViewModel.feeOtherCurrency {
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
}

#Preview {
    DashboardView(viewModel: DashboardViewModel(api: MockApiManager()))
}
