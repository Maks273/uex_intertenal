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
    @State private var searchText: String = ""
    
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
        VStack(spacing: 0) {
            HStack {
                Text("Select Currency")
                    .customFont(font: .robotoBold, size: .headline)
                    .foregroundStyle(.primaryText)
                
                Spacer()
                
                Button {
                    onDismiss()
                } label: {
                    Image(systemName: "xmark")
                        .foregroundStyle(.primaryText)
                        .font(.system(size: 16, weight: .medium))
                        .frame(width: 24, height: 24)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            
            HStack(alignment: .center, spacing: 11) {
                Image(.searchIc)
                    .resizable()
                    .frame(width: 16, height: 16)
                    .foregroundStyle(.tertiaryText)
                
                TextField("", text: $searchText)
                    .placeholder(when: searchText.isEmpty) {
                        Text("Search")
                            .customFont(font: .robotoMedium, size: .body)
                            .foregroundStyle(.tertiaryText)
                    }
                    .customFont(font: .robotoMedium, size: .body)
                    .foregroundStyle(.primaryText)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)
            }
            .padding(.horizontal, 15)
            .padding(.vertical, 10)
            .background(.white.opacity(0.1))
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .padding(.horizontal, 16)
            .padding(.bottom, 12)
            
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
                                    RemoteImageView(imageUrl: currency.logoUrl, currencyCode: currency.code)
                                        .frame(width: 32, height: 32)
                                        .clipShape(Circle())
                                    
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(currency.code)
                                            .customFont(font: .robotoBold, size: .headline)
                                            .foregroundStyle(.primaryText)
                                        
                                        Text(currency.name)
                                            .customFont(font: .robotoRegular, size: .footnote)
                                            .foregroundStyle(.tertiaryText)
                                    }
                                    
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
                                    .padding(.leading, 60)
                            }
                        }
                    }
                }
            }
            .frame(height: 300)
        }
        .frame(width: min(UIScreen.main.bounds.width - 40, 400))
        .background(.primaryBackground)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .inset(by: 0.5)
                .stroke(.primaryGreen.opacity(0.1), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.3), radius: 10, x: 0, y: 5)
    }
}
