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
        HStack(alignment: .center, spacing: 12) {
            ZStack {
                Circle()
                    .fill(Color.primaryYellow.opacity(0.2))
                    .frame(width: 24, height: 24)
                
                Circle()
                    .fill(Color.primaryYellow)
                    .frame(width: 21, height: 21)
                
                Image(systemName: "exclamationmark")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(Color.black.opacity(0.8))
            }
            
            Text("Only send \(viewModel.selectedCurrencyCode) on \(viewModel.selectedNetworkDisplayName) network to this address, receiving any other coin will result in permanent loss.")
                .customFont(font: .robotoRegular, size: .body)
                .foregroundStyle(.primaryText)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, 15)
        .padding(.horizontal, 20)
        .background(Color.primaryYellow.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    private var recipientField: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Enter the wallet address or email of the user UEX US")
                .customFont(font: .robotoBold, size: .body)
                .foregroundStyle(.primaryText)
            
            HStack(spacing: 8) {
                TextField("Recipient Wallet or Email", text: $viewModel.recipientText)
                    .customFont(font: .robotoRegular, size: .headline)
                    .foregroundStyle(.primaryText)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                
                Button {
                    router.push(.sendCryptoSelectAddress(viewModel))
                } label: {
                    Image(.bookIc)
                        .frame(width: 30, height: 30)
                        .background(Color.primaryBlue.opacity(0.1))
                        .clipShape(Circle())
                }
            }
            .padding(.all, 12)
            .background(Color.primaryBackground)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.white.opacity(0.08), lineWidth: 1)
            )
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    private var amountField: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                TextField("Amount", text: $viewModel.amountText)
                    .customFont(font: .robotoRegular, size: .headline)
                    .foregroundStyle(.primaryText)
                    .keyboardType(.decimalPad)
                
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
            .padding(.all, 12)
            .background(Color.primaryBackground)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.white.opacity(0.08), lineWidth: 1)
            )
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    private var summarySection: some View {
        VStack(alignment: .leading, spacing: 8) {
            infoRow(title: "Account \(viewModel.accountNameText)", value: viewModel.transferAmountText)
            infoRow(title: "Network", value: viewModel.selectedNetworkDisplayName)
            infoRow(title: "Fee", value: viewModel.feeText)
            infoRow(title: "Total (including fees)", value: viewModel.totalAmountText)
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    private func infoRow(title: String, value: String) -> some View {
        VStack(spacing: 5) {
            HStack(spacing: 8) {
                Text(title)
                    .customFont(font: .robotoBold, size: .headline)
                    .foregroundStyle(.primaryText)
                
                Spacer()
                
                Text(value)
                    .customFont(font: .robotoRegular, size: .headline)
                    .foregroundStyle(.primaryText)
            }
            Rectangle()
                .frame(height: 1)
                .foregroundColor(Color.primaryGreenBorder.opacity(0.1))
        }
    }
}

#Preview {
    SendCryptoFormView(viewModel: SendCryptoViewModel(api: MockApiManager()))
        .environmentObject(Router())
}

