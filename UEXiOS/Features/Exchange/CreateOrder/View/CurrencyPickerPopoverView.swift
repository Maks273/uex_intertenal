//
//  CurrencyPickerPopoverView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 12.01.2026.
//

import Foundation
import SwiftUI

// MARK: - Currency Picker Popover View
struct CurrencyPickerPopoverView: View {
    let currencies: [ExchangeCurrency]
    let selectedCurrency: ExchangeCurrency?
    let onSelect: (ExchangeCurrency) -> Void
    let onDismiss: () -> Void
    let title: String
    let headerTitle: String
    let searchPlaceholder: String
    let showsIcon: Bool
    let showsHeaderTitle: Bool
    let showsTopBarOnAppear: Bool
    let showsTopBarOnDismiss: Bool
    let onRefresh: (() async -> Void)?
    let headerOption: ExchangeCurrency?
    let searchText: Binding<String>?
    let emptyStateMessage: String
    @StateObject private var viewModel: CurrencySelectionViewModel
    @FocusState private var isSearchFocused: Bool
    
    init(
        currencies: [ExchangeCurrency],
        selectedCurrency: ExchangeCurrency?,
        onSelect: @escaping (ExchangeCurrency) -> Void,
        onDismiss: @escaping () -> Void,
        title: String = "Select currencies",
        headerTitle: String = "All currency",
        searchPlaceholder: String = "Search",
        showsIcon: Bool = true,
        showsHeaderTitle: Bool = false,
        showsTopBarOnAppear: Bool = true,
        showsTopBarOnDismiss: Bool = true,
        onRefresh: (() async -> Void)? = nil,
        headerOption: ExchangeCurrency? = nil,
        searchText: Binding<String>? = nil,
        emptyStateMessage: String = "No currencies found"
    ) {
        self.currencies = currencies
        self.emptyStateMessage = emptyStateMessage
        self.selectedCurrency = selectedCurrency
        self.onSelect = onSelect
        self.onDismiss = onDismiss
        self.title = title
        self.headerTitle = headerTitle
        self.searchPlaceholder = searchPlaceholder
        self.showsIcon = showsIcon
        self.showsHeaderTitle = showsHeaderTitle
        self.showsTopBarOnAppear = showsTopBarOnAppear
        self.showsTopBarOnDismiss = showsTopBarOnDismiss
        self.onRefresh = onRefresh
        self.headerOption = headerOption
        self.searchText = searchText
        _viewModel = StateObject(wrappedValue: CurrencySelectionViewModel(currencies: currencies, showsIcon: showsIcon))
        if let searchText {
            _viewModel.wrappedValue.searchText = searchText.wrappedValue
        }
    }
    
    var body: some View {
        GeometryReader { proxy in
            let filteredCurrencies = viewModel.filteredCurrencies
            ZStack(alignment: .top) {
                Image(.backgraundBlur)
                    .resizable()
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                VStack(spacing: 0) {
                        HStack {
                            Text(title)
                                .customFont(font: .robotoBold, size: .title2)
                                .foregroundStyle(.primaryText)
                            
                            Spacer()
                            
                            RoundIconButton(image: Image(systemName: "xmark"),
                                            imageSize:  CGSize(width: 12, height: 12)) {
                                onDismiss()
                            }
                        }
                        .padding(.horizontal, 27)
                        .padding(.top, 23)
                        .padding(.bottom, 16)
                        
                        HStack(alignment: .center, spacing: 11) {
                            Image(.searchIc)
                                .resizable()
                                .scaledToFit()
                                .frame(width: 30, height: 30)
                                .foregroundStyle(.tertiaryText)
                            
                            TextField("", text: searchTextBinding)
                                .placeholder(when: viewModel.searchText.isEmpty) {
                                    Text(searchPlaceholder)
                                        .customFont(font: .robotoMedium, size: .body)
                                        .foregroundStyle(.tertiaryText)
                                }
                                .customFont(font: .robotoMedium, size: .body)
                                .foregroundStyle(.primaryText)
                                .autocorrectionDisabled()
                                .textInputAutocapitalization(.never)
                                .submitLabel(.done)
                                .focused($isSearchFocused)
                                .onSubmit {
                                    hideKeyboard()
                                }
                        }
                        .padding(.horizontal, 15)
                        .padding(.vertical, 10)
                        .background(.white.opacity(0.1))
                        .clipShape(RoundedRectangle(cornerRadius: 35))
                        .padding(.horizontal, 16)
                        .padding(.bottom, 16)
                    }
                    .background(.primaryBackground)
                    
                    Group {
                        if let headerOption {
                            Button {
                                onSelect(headerOption)
                            } label: {
                                HStack {
                                    Text(headerTitle)
                                        .customFont(font: .robotoBold, size: .headline)
                                        .foregroundStyle(.primaryText)
                                    
                                    Spacer()
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 12)
                                .background(Color.white.opacity(0.08))
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(PlainButtonStyle())
                        } else if showsHeaderTitle {
                            Text(headerTitle)
                                .customFont(font: .robotoBold, size: .headline)
                                .foregroundStyle(.primaryText)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 12)
                                .background(Color.white.opacity(0.08))
                        }
                    }
                    .overlay(alignment: .top) {
                        if headerOption != nil || showsHeaderTitle {
                            Rectangle()
                                .frame(height: 1)
                                .foregroundStyle(Color.white.opacity(0.08))
                        }
                    }
                    .overlay(alignment: .bottom) {
                        if headerOption != nil || showsHeaderTitle {
                            Rectangle()
                                .frame(height: 1)
                                .foregroundStyle(Color.white.opacity(0.08))
                        }
                    }
                    
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        if filteredCurrencies.isEmpty {
                            Text(emptyStateMessage)
                                .customFont(font: .robotoRegular, size: .body)
                                .foregroundStyle(.tertiaryText)
                                .padding(.vertical, 20)
                                .frame(maxWidth: .infinity)
                        } else {
                            ForEach(filteredCurrencies) { currency in
                                currencyRow(
                                    currency,
                                    isFirst: currency.id == filteredCurrencies.first?.id,
                                    isLast: currency.id == filteredCurrencies.last?.id
                                )
                            }
                        }
                    }
                }
                    .refreshable {
                        if let onRefresh {
                            await onRefresh()
                        }
                    }
                    .scrollDismissesKeyboard(.immediately)
                }
                .background(Color.primaryBackground.ignoresSafeArea(edges: .bottom))
                .clipShape(RoundedCorner(radius: 23, corners: [.topLeft, .topRight]))
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                .ignoresSafeArea(edges: .bottom)
            }
            .contentShape(Rectangle())
            .onTapGesture {
                if isSearchFocused {
                    isSearchFocused = false
                }
                hideKeyboard()
            }
            .onChange(of: currencies.map(\.id)) { _ in
                viewModel.updateCurrencies(currencies)
            }
            .onChange(of: searchText?.wrappedValue) { _, newValue in
                guard searchText != nil else { return }
                viewModel.searchText = newValue ?? ""
            }
            .onAppear {
                if let searchText {
                    viewModel.searchText = searchText.wrappedValue
                }
            }
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") {
                        isSearchFocused = false
                        hideKeyboard()
                    }
                    .foregroundStyle(.primaryText)
                }
            }
        }
    }

    private var searchTextBinding: Binding<String> {
        if let searchText {
            return Binding(
                get: { searchText.wrappedValue },
                set: { newValue in
                    searchText.wrappedValue = newValue
                    viewModel.searchText = newValue
                }
            )
        }
        return $viewModel.searchText
    }

    //MARK: currencyRow
    @ViewBuilder
    private func currencyRow(_ currency: ExchangeCurrency, isFirst: Bool, isLast: Bool) -> some View {
        Button {
            onSelect(currency)
        } label: {
            HStack(alignment: .center, spacing: 15) {
                if showsIcon {
                    RemoteImageView(imageUrl: currency.logoUrl, currencyCode: currency.code)
                        .frame(width: 28, height: 28)
                        .clipShape(Circle())
                }

                Text(currency.code)
                    .customFont(font: .robotoBold, size: .headline)
                    .foregroundStyle(.primaryText)

                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(selectedCurrency?.id == currency.id ? Color.white.opacity(0.15) : Color.clear)
            .overlay(alignment: .top) {
                Rectangle()
                    .frame(height: 1)
                    .foregroundStyle(selectedCurrency?.id == currency.id ? Color.white.opacity(0.15) : Color.white.opacity(0.1))
                    .opacity(isFirst ? 1 : 0)
            }
            .overlay(alignment: .bottom) {
                Rectangle()
                    .frame(height: 1)
                    .foregroundStyle(selectedCurrency?.id == currency.id ? Color.white.opacity(0.15) : Color.white.opacity(0.1))
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(PlainButtonStyle())

        if !isLast {
            Divider()
                .background(.white.opacity(0.1))
        }
    }
}

//MARK: Preview
#Preview {
    CurrencyPickerPopoverView(
        currencies: [
            ExchangeCurrency(
                id: 1,
                code: "BTC",
                name: "Bitcoin",
                symbol: "BTC",
                logo: "btc.png",
                decimal: 8,
                balance: "0.5",
                balanceUsd: "20000"
            ),
            ExchangeCurrency(
                id: 2,
                code: "ETH",
                name: "Ethereum",
                symbol: "ETH",
                logo: "eth.png",
                decimal: 8,
                balance: "1.2",
                balanceUsd: "2500"
            ),
            ExchangeCurrency(
                id: 3,
                code: "ADA",
                name: "Cardano",
                symbol: "ADA",
                logo: "ada.png",
                decimal: 6,
                balance: "3000",
                balanceUsd: "1200"
            )
        ],
        selectedCurrency: ExchangeCurrency(
            id: 1,
            code: "BTC",
            name: "Bitcoin",
            symbol: "BTC",
            logo: "btc.png",
            decimal: 8,
            balance: "0.5",
            balanceUsd: "20000"
        ),
        onSelect: { _ in },
        onDismiss: { }
    )
}
