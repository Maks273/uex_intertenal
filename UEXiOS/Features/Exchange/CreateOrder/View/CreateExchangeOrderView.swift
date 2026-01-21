//
//  CreateExchangeOrderView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 02.12.2025.
//

import SwiftUI

struct CreateExchangeOrderView: View {
    @StateObject private var viewModel: ExchangeViewModel
    @State private var showFromCurrencyPicker = false
    @State private var showToCurrencyPicker = false
    @FocusState private var isFromAmountFocused: Bool
    @State private var previousAmount: String = ""
    private let onReviewOrder: (() -> Void)?
    
    private var isCurrencyPickerVisible: Bool {
        showFromCurrencyPicker || showToCurrencyPicker
    }
    
    init(viewModel: ExchangeViewModel, onReviewOrder: (() -> Void)? = nil) {
        _viewModel = StateObject(wrappedValue: viewModel)
        self.onReviewOrder = onReviewOrder
    }
    
    // MARK: - Body
    var body: some View {
        VStack(alignment: .center, spacing: 3) {
            fromSection
            balanceAndPercentageButtons
            swapButton
            toSection
            exchangeRateView
            reviewOrderButton
        }
        .padding(.horizontal, 25)
        .padding(.vertical, 15)
        .background(gradientBackground)
        .cornerRadius(35)
        .overlay(borderOverlay)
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
        .toolbar {
            ToolbarItem(placement: .keyboard) {
                HStack {
                    Spacer()
                    Button("Done") {
                        isFromAmountFocused = false
                    }
                }
            }
        }
        .onChange(of: showFromCurrencyPicker) { _ in
            updateTabBarVisibility()
        }
        .onChange(of: showToCurrencyPicker) { _ in
            updateTabBarVisibility()
        }
        .fullScreenCover(isPresented: $showFromCurrencyPicker) {
            CurrencyPickerPopoverView(
                currencies: viewModel.filteredCurrencies,
                selectedCurrency: viewModel.selectedFromCurrency,
                onSelect: { currency in
                    viewModel.selectFromCurrency(currency)
                    showFromCurrencyPicker = false
                },
                onDismiss: {
                    showFromCurrencyPicker = false
                },
                showsTopBarOnAppear: false,
                showsTopBarOnDismiss: false,
                onRefresh: {
                    await viewModel.loadCurrencies()
                }
            )
        }
        .fullScreenCover(isPresented: $showToCurrencyPicker) {
            CurrencyPickerPopoverView(
                currencies: viewModel.filteredCurrencies.filter { $0.id != viewModel.selectedFromCurrency?.id },
                selectedCurrency: viewModel.selectedToCurrency,
                onSelect: { currency in
                    viewModel.selectToCurrency(currency)
                    showToCurrencyPicker = false
                },
                onDismiss: {
                    showToCurrencyPicker = false
                },
                showsTopBarOnAppear: false,
                showsTopBarOnDismiss: false,
                onRefresh: {
                    await viewModel.loadCurrencies()
                }
            )
        }
    }
    
    // MARK: - Views
    private var fromSection: some View {
        VStack(alignment: .leading, spacing: 5) {
            sectionHeader("FROM")
            currencyInputField(
                currency: viewModel.selectedFromCurrency,
                amount: $viewModel.fromAmount,
                isFocused: $isFromAmountFocused,
                onCurrencyTap: { showFromCurrencyPicker = true },
                onAmountChange: handleAmountChange
            )
        }
    }
    
    private var toSection: some View {
        VStack(alignment: .leading, spacing: 5) {
            sectionHeader("TO")
            currencyDisplayField(
                currency: viewModel.selectedToCurrency,
                amount: viewModel.toAmount,
                isLoading: viewModel.isLoadingRate,
                onCurrencyTap: { showToCurrencyPicker = true }
            )
            toBalanceView
        }
    }
    
    // MARK: - Helper Views
    private func sectionHeader(_ title: String) -> some View {
        HStack {
            Spacer()
            Text(title)
        }
        .customFont(font: .robotoBold, size: .body)
        .foregroundStyle(.primaryText)
        .padding(.trailing, 10)
    }
    
    private func currencyInputField(
        currency: ExchangeCurrency?,
        amount: Binding<String>,
        isFocused: FocusState<Bool>.Binding,
        onCurrencyTap: @escaping () -> Void,
        onAmountChange: @escaping (String, String) -> Void
    ) -> some View {
        HStack(alignment: .center, spacing: 5) {
            currencySelectorButton(
                currency: currency,
                onTap: onCurrencyTap
            )
            
            Spacer()
            
            TextField("", text: amount)
                .frame(maxWidth: .infinity, alignment: .trailing)
                .lineLimit(1)
                .multilineTextAlignment(.trailing)
                .keyboardType(.decimalPad)
                .foregroundStyle(.primaryText)
                .focused(isFocused)
                .toolbar {
                    ToolbarItem(placement: .keyboard) {
                        HStack {
                            Spacer()
                            Button("Done") {
                                isFocused.wrappedValue = false
                            }
                        }
                    }
                }
                .placeholder(when: amount.wrappedValue.isEmpty) {
                    Text("0")
                        .frame(maxWidth: .infinity, alignment: .trailing)
                        .foregroundStyle(.primaryText)
                }
                .onChange(of: amount.wrappedValue) { newValue in
                    onAmountChange(previousAmount, newValue)
                    previousAmount = newValue
                }
                .onAppear {
                    previousAmount = amount.wrappedValue
                }
        }
        .customFont(font: .robotoBold, size: .headline)
        .padding(.vertical, 10)
        .padding(.leading, 10)
        .padding(.trailing, 25)
        .overlay(inputFieldBorder)
    }
    
    private func currencyDisplayField(
        currency: ExchangeCurrency?,
        amount: String,
        isLoading: Bool,
        onCurrencyTap: @escaping () -> Void
    ) -> some View {
        HStack(alignment: .center, spacing: 5) {
            currencySelectorButton(
                currency: currency,
                onTap: onCurrencyTap
            )
            
            Spacer()
            
            if isLoading {
                ProgressView()
                    .frame(maxWidth: .infinity, alignment: .trailing)
            } else {
                Text(amount.isEmpty ? "0" : amount)
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    .foregroundStyle(.primaryText)
            }
        }
        .customFont(font: .robotoBold, size: .headline)
        .padding(.vertical, 10)
        .padding(.leading, 10)
        .padding(.trailing, 25)
        .overlay(inputFieldBorder)
    }
    
    private func currencySelectorButton(
        currency: ExchangeCurrency?,
        onTap: @escaping () -> Void
    ) -> some View {
        Button(action: onTap) {
            HStack(alignment: .center, spacing: 5) {
                if let currency {
                    HStack(spacing: 5) {
                        RemoteImageView(imageUrl: currency.logoUrl, currencyCode: currency.code)
                            .frame(width: 20, height: 20)
                            .clipShape(Circle())
                        
                        Text(currency.code)
                            .customFont(font: .robotoBold, size: .headline)
                            .foregroundStyle(.primaryText)
                    }
                } else {
                    Text("Select")
                        .customFont(font: .robotoBold, size: .headline)
                        .foregroundStyle(.tertiaryText)
                }
                
                Image(.dropdownDownArrowIc)
            }
            .padding(.vertical, 7.5)
            .padding(.horizontal, 15)
            .background(.white.opacity(0.1))
            .clipShape(RoundedRectangle(cornerRadius: 15))
        }
    }
    
    private var inputFieldBorder: some View {
        RoundedRectangle(cornerRadius: 15)
            .inset(by: 0.5)
            .stroke(.primaryGreen.opacity(0.1), lineWidth: 1)
    }
    
    private var balanceAndPercentageButtons: some View {
        HStack(alignment: .center, spacing: 5) {
            Text("Balance: \(viewModel.fromCurrencyBalance)")
                .customFont(font: .robotoRegular, size: .body)
                .foregroundStyle(.primaryText)
            
            Spacer()
            
            if viewModel.selectedFromCurrency != nil {
                percentageButtons
            }
        }
        .padding(.horizontal, 10)
        .padding(.top, 5)
    }
    
    private var percentageButtons: some View {
        HStack(spacing: 3) {
            percentageButton(0.1, label: "10%")
            percentageButton(0.5, label: "50%")
            percentageButton(0.8, label: "80%")
            percentageButton(1.0, label: "MAX")
        }
    }
    
    private func percentageButton(_ percentage: Double, label: String) -> some View {
        Button {
            setPercentage(percentage)
        } label: {
            Text(label)
                .customFont(font: .robotoMedium, size: .footnote)
                .foregroundStyle(.tertiaryText)
        }
    }
    
    private var swapButton: some View {
        Button {
            viewModel.swapCurrencies()
        } label: {
            Image(.exchangeArrowsIc)
                .padding(.all, 10)
                .background(.white.opacity(0.1))
                .clipShape(Circle())
        }
        .disabled(viewModel.selectedFromCurrency == nil || viewModel.selectedToCurrency == nil)
    }
    
    private var toBalanceView: some View {
        Text("Balance: \(viewModel.toCurrencyBalance)")
            .frame(maxWidth: .infinity, alignment: .leading)
            .customFont()
            .foregroundStyle(.primaryText)
            .padding(.horizontal, 10)
    }
    
    private var exchangeRateView: some View {
        Group {
            //if !viewModel.formattedExchangeRate.isEmpty {
                Text("Exchange rate - \(viewModel.formattedExchangeRate)")
                    .frame(maxWidth: .infinity, alignment: .center)
                    .customFont(font: .robotoRegular, size: .footnote)
                    .foregroundStyle(.primaryText)
                    .lineLimit(1)
                    .padding(.vertical, 10)
                    .background(.primaryGreen.opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                    .padding(.top, 5)
           // }
        }
    }
    
    private var reviewOrderButton: some View {
        Button {
            if let onReviewOrder {
                onReviewOrder()
            } else {
                viewModel.nextStep()
            }
        } label: {
            HStack(alignment: .center,spacing: 10) {
                Text("Review order")
                    .customFont(font: .robotoBold, size: .headline)
                Image(.arrowForwardIc)
                    .renderingMode(.template)
                    .foregroundStyle(.primaryButtonText)
                    .scaleEffect(1.1)
                    .shadow(color: .primaryButtonText.opacity(0.6), radius: 0.5)
            }
            .padding(.vertical, 2)
            .padding(.horizontal, 25)
            .buttonStyle(.primary)
        }
        .disabled(!canProceed)
        .padding(.top, 20)
        .padding(.horizontal, 50)
    }
    
    // MARK: - Background & Overlays
    private var gradientBackground: some View {
        LinearGradient(
            stops: [
                Gradient.Stop(color: Color(red: 0, green: 1, blue: 0.68), location: 0.00),
                Gradient.Stop(color: Color(red: 0, green: 0.22, blue: 0.47), location: 1.00),
            ],
            startPoint: UnitPoint(x: 0.5, y: 0),
            endPoint: UnitPoint(x: 0.5, y: 1)
        )
        .opacity(0.1)
    }
    
    private var borderOverlay: some View {
        RoundedRectangle(cornerRadius: 35)
            .inset(by: 0.5)
            .stroke(.primaryGreen.opacity(0.1), lineWidth: 1)
    }
    
    // MARK: - Methods
    private func handleAmountChange(oldValue: String, newValue: String) {
        let filtered = newValue.filter { "0123456789.".contains($0) }
        if filtered != newValue {
            viewModel.fromAmount = filtered
            return
        }
        
        if filtered.hasPrefix(".") {
            viewModel.fromAmount = "0" + filtered
            return
        }
        
        let components = filtered.components(separatedBy: ".")
        if components.count > 2 {
            viewModel.fromAmount = oldValue
            return
        }
        
        if let decimalPlaces = viewModel.selectedFromCurrency?.decimal,
           let decimalIndex = filtered.firstIndex(of: ".") {
            let afterDecimal = filtered[filtered.index(after: decimalIndex)...]
            if afterDecimal.count > decimalPlaces {
                viewModel.fromAmount = oldValue
                return
            }
        }
        
        if !newValue.isEmpty {
            Task {
                await viewModel.calculateRate()
            }
        } else {
            viewModel.toAmount = ""
        }
    }
    
    private var canProceed: Bool {
        viewModel.selectedFromCurrency != nil &&
        viewModel.selectedToCurrency != nil &&
        !viewModel.fromAmount.isEmpty &&
        viewModel.exchangeRate != nil
    }
    
    private func updateTabBarVisibility() {
        if isCurrencyPickerVisible {
//            NotificationCenter.default.post(name: .hideTabBar, object: nil)
        } else {
//            NotificationCenter.default.post(name: .showTabBar, object: nil)
        }
    }
    
    private func setPercentage(_ percentage: Double) {
        guard let balanceString = viewModel.selectedFromCurrency?.balance,
              let balance = Double(balanceString),
              balance > 0 else { return }
        
        let amount = balance * percentage
        let decimalPlaces = viewModel.selectedFromCurrency?.decimal ?? 8
        let formattedAmount = String(format: "%.\(decimalPlaces)f", amount)
        
        let trimmed = formattedAmount.trimmingCharacters(in: CharacterSet(charactersIn: "0"))
        if trimmed.hasSuffix(".") {
            viewModel.fromAmount = String(trimmed.dropLast())
        } else {
            viewModel.fromAmount = trimmed
        }
        
        Task {
            await viewModel.calculateRate()
        }
    }
}

#Preview {
    CreateExchangeOrderView(viewModel: ExchangeViewModel(api: MockApiManager()))
        .padding()
        .background(Color.primaryBackground)
}

