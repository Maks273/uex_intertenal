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
        // Floating popover
        VStack(spacing: 0) {
            // Header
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
                        .frame(width: 24, height: 24)
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 15)
            
            // Search bar
            HStack(alignment: .center, spacing: 11) {
                Image(.searchIc)
                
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
            .padding(.horizontal, 10)
            .padding(.vertical, 7.5)
            .background(.white.opacity(0.1))
            .clipShape(RoundedRectangle(cornerRadius: 35))
            .padding(.horizontal, 20)
            .padding(.bottom, 10)
            
            // Currency list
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
                                HStack(alignment: .center, spacing: 10) {
                                    RemoteImageView(imageUrl: currency.logoUrl, currencyCode: currency.code)
                                        .frame(width: 28, height: 28)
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
                                    
                                    if let balance = currency.balance, !balance.isEmpty {
                                        Text(formatBalance(balance))
                                            .customFont(font: .robotoRegular, size: .footnote)
                                            .foregroundStyle(.tertiaryText)
                                    }
                                    
                                    if selectedCurrency?.id == currency.id {
                                        Image(systemName: "checkmark")
                                            .foregroundStyle(.primaryGreen)
                                    }
                                }
                                .padding(.horizontal, 20)
                                .padding(.vertical, 12)
                                .background(selectedCurrency?.id == currency.id ? Color.primaryBlue.opacity(0.1) : Color(hex: "#081327"))
                                
                                Rectangle()
                                    .frame(height: 1)
                                    .foregroundStyle(.white.opacity(0.1))
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                }
            }
            .frame(maxHeight: 400)
        }
        .frame(width: UIScreen.main.bounds.width - 40)
        .background(.primaryBackground)
        .clipShape(RoundedRectangle(cornerRadius: 15))
        .overlay(
            RoundedRectangle(cornerRadius: 15)
                .inset(by: 0.5)
                .stroke(.primaryGreen.opacity(0.1), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.3), radius: 10, x: 0, y: 5)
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
