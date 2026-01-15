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
    let headerOption: ExchangeCurrency?
    @State private var searchText: String = ""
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
        headerOption: ExchangeCurrency? = nil
    ) {
        self.currencies = currencies
        self.selectedCurrency = selectedCurrency
        self.onSelect = onSelect
        self.onDismiss = onDismiss
        self.title = title
        self.headerTitle = headerTitle
        self.searchPlaceholder = searchPlaceholder
        self.showsIcon = showsIcon
        self.headerOption = headerOption
    }
    
    var filteredCurrencies: [ExchangeCurrency] {
        if searchText.isEmpty {
            return currencies
        }
        return currencies.filter { currency in
            currency.code.localizedCaseInsensitiveContains(searchText) ||
            currency.name.localizedCaseInsensitiveContains(searchText)
        }
    }
    
    var body: some View {
        ZStack(alignment: .top) {
            Color.primaryBackground
                .ignoresSafeArea()

            VisualEffectView(effect: UIBlurEffect(style: .systemUltraThinMaterialDark))
                .frame(height: 80)
                .frame(maxWidth: .infinity, alignment: .top)
                .ignoresSafeArea(edges: .top)
                .allowsHitTesting(false)
            
            VStack(spacing: 0) {
                VStack(spacing: 0) {
                    HStack {
                        Text(title)
                            .customFont(font: .robotoBold, size: .title2)
                            .foregroundStyle(.primaryText)
                        
                        Spacer()
                        
                        Button {
                            onDismiss()
                        } label: {
                            Image(systemName: "xmark")
                                .foregroundStyle(.primaryText)
                                .font(.system(size: 16, weight: .medium))
                                .frame(width: 18, height: 18)
                                .padding(12)
                                .background(.white.opacity(0.1))
                                .clipShape(Circle())
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 12)
                    .padding(.bottom, 10)
                    
                    HStack(alignment: .center, spacing: 11) {
                        Image(.searchIc)
                            .resizable()
                            .frame(width: 26, height: 26)
                            .foregroundStyle(.tertiaryText)
                        
                        TextField("", text: $searchText)
                            .placeholder(when: searchText.isEmpty) {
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
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                    .padding(.horizontal, 16)
                    .padding(.bottom, 12)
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
                                
                                if selectedCurrency?.id == headerOption.id {
                                    Image(systemName: "checkmark")
                                        .foregroundStyle(.primaryBlue)
                                        .font(.system(size: 16, weight: .semibold))
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 10)
                            .background(Color.white.opacity(0.08))
                        }
                        .buttonStyle(PlainButtonStyle())
                    } else {
                        Text(headerTitle)
                            .customFont(font: .robotoBold, size: .headline)
                            .foregroundStyle(.primaryText)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 10)
                            .background(Color.white.opacity(0.08))
                    }
                }
                .overlay(alignment: .top) {
                    Rectangle()
                        .frame(height: 1)
                        .foregroundStyle(Color.white.opacity(0.08))
                }
                .overlay(alignment: .bottom) {
                    Rectangle()
                        .frame(height: 1)
                        .foregroundStyle(Color.white.opacity(0.08))
                }
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        if filteredCurrencies.isEmpty {
                            Text("No currencies found")
                                .customFont(font: .robotoRegular, size: .body)
                                .foregroundStyle(.tertiaryText)
                                .padding(.vertical, 20)
                                .frame(maxWidth: .infinity)
                        } else {
                            ForEach(filteredCurrencies) { currency in
                                Button {
                                    onSelect(currency)
                                } label: {
                                    HStack(alignment: .center, spacing: 12) {
                                        if showsIcon {
                                            RemoteImageView(imageUrl: currency.logoUrl, currencyCode: currency.code)
                                                .frame(width: 32, height: 32)
                                                .clipShape(Circle())
                                        }
                                        
                                        Text(currency.code)
                                            .customFont(font: .robotoBold, size: .headline)
                                            .foregroundStyle(.primaryText)
                                        
                                        Spacer()
                                        
                                        if selectedCurrency?.id == currency.id {
                                            Image(systemName: "checkmark")
                                                .foregroundStyle(.primaryGreen)
                                                .font(.system(size: 16, weight: .semibold))
                                        }
                                    }
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 12)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .background(selectedCurrency?.id == currency.id ? Color.primaryBlue.opacity(0.15) : Color.clear)
                                }
                                .buttonStyle(PlainButtonStyle())
                                
                                if currency.id != filteredCurrencies.last?.id {
                                    Divider()
                                        .background(.white.opacity(0.1))
                                }
                            }
                        }
                    }
                }
            }
            .background(.primaryBackground)
            .clipShape(RoundedCorner(radius: 18, corners: [.topLeft, .topRight]))
            .padding(.top, 12)
            .padding(.bottom, 20)
        }
    }
}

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
