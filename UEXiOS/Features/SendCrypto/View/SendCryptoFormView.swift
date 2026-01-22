//
//  SendCryptoFormView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 22.01.2026.
//

import SwiftUI

struct SendCryptoFormView: View {
    @EnvironmentObject private var router: Router
    @StateObject private var viewModel: SendCryptoViewModel
    
    init(viewModel: SendCryptoViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }
    
    var body: some View {
        VStack(alignment: .center, spacing: 16) {
            UexNavigationView(title: "Send Crypto") {
                router.pop()
            }
            
            PaddedScrollView(verticalPadding: 0, horizontalPadding: 23) {
                VStack(alignment: .leading, spacing: 20) {
                    warningBanner
                    
                    recipientField
                    
                    amountField
                    
                    summarySection
                    
                    Button {
                        router.push(.sendCryptoConfirm(viewModel))
                    } label: {
                        HStack(alignment: .center, spacing: 10) {
                            Text("Review order")
                                .customFont(font: .robotoBold, size: .headline)
                                                        
                            Image(.arrowForwardIc)
                                .renderingMode(.template)
                                .foregroundStyle(.primaryButtonText)
                        }
                        .padding(.horizontal, 18)
                        .buttonStyle(.primary, isDisabled: !viewModel.isReviewEnabled)
                    }
                    .disabled(!viewModel.isReviewEnabled)
                    .opacity(viewModel.isReviewEnabled ? 1 : 0.6)
                }
                .padding(.top, 6)
            }
        }
        .background(
            Image(.background2Ic)
                .resizable()
                .ignoresSafeArea()
                .scaledToFill()
        )
        .navigationBarBackButtonHidden()
    }
    
    private var warningBanner: some View {
        WarningBannerView(
            text: "Only send \(viewModel.selectedCurrencyCode) on \(viewModel.selectedNetworkDisplayName) network to this address, receiving any other coin will result in permanent loss.",
            style: .regular
        )
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    private var recipientField: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Enter the wallet address or email of the user UEX US")
                .customFont(font: .robotoBold, size: .body)
                .foregroundStyle(.primaryText)
            
            FormFieldView(
                text: $viewModel.recipientText,
                placeholder: "Recipient Wallet or Email",
                keyboardType: .emailAddress,
                textInputAutocapitalization: .never
            ) {
                Button {
                    router.push(.sendCryptoSelectAddress(viewModel))
                } label: {
                    Image(.bookIc)
                        .frame(width: 30, height: 30)
                        .background(Color.primaryBlue.opacity(0.1))
                        .clipShape(Circle())
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    private var amountField: some View {
        VStack(alignment: .leading, spacing: 8) {
            FormFieldView(
                text: $viewModel.amountText,
                placeholder: "Amount",
                keyboardType: .decimalPad,
                textInputAutocapitalization: nil
            ) {
                Button {
                    viewModel.setMaxAmount()
                } label: {
                    Text("Max")
                        .customFont(font: .robotoRegular, size: .headline)
                        .foregroundStyle(.primaryBlue)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Color.white.opacity(0.05))
                        .clipShape(RoundedRectangle(cornerRadius: 15))
                        .overlay(
                            RoundedRectangle(cornerRadius: 15)
                                .stroke(Color.white.opacity(0.08), lineWidth: 1)
                        )
                }
                
                Text(viewModel.selectedCurrencyCode)
                    .customFont(font: .robotoRegular, size: .headline)
                    .foregroundStyle(.primaryText)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    private var summarySection: some View {
        KeyValueListView {
            KeyValueRowView(title: "Account \(viewModel.accountNameText)", value: viewModel.transferAmountText)
            KeyValueRowView(title: "Network", value: viewModel.selectedNetworkDisplayName)
            KeyValueRowView(title: "Fee", value: "(\(viewModel.feeText))")
            KeyValueRowView(title: "Total (including fees)", value: viewModel.totalAmountText, showsDivider: false)
        }
    }
}

#Preview {
    SendCryptoFormView(viewModel: SendCryptoViewModel(api: MockApiManager()))
        .environmentObject(Router())
}

