//
//  SendCryptoConfirmView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 22.01.2026.
//

import SwiftUI

struct SendCryptoConfirmView: View {
    @EnvironmentObject private var router: Router
    @StateObject private var viewModel: SendCryptoViewModel
    
    init(viewModel: SendCryptoViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }
    
    var body: some View {
        VStack(alignment: .center, spacing: 16) {
            UexNavigationView(title: "Confirm Your Transfer") {
                router.pop()
            }
            .padding(.horizontal, 23)
            
            PaddedScrollView(verticalPadding: 0, horizontalPadding: 23) {
                VStack(alignment: .leading, spacing: 16) {
                    warningSection
                    
                    recipientSection
                    
                    KeyValueListView {
                        KeyValueRowView(title: "Network", value: viewModel.selectedNetworkDisplayName)
                        KeyValueRowView(title: "Transfer Amount", value: viewModel.transferAmountText)
                        KeyValueRowView(title: "Fee", value: viewModel.feeText)
                        KeyValueRowView(
                            title: "Total",
                            value: viewModel.totalAmountText,
                            titleColor: .primaryLightBlue,
                            valueColor: .primaryLightBlue,
                            showsDivider: false,
                            isHighlighted: true
                        )
                    }
                    
                    
                    Button {
                        viewModel.confirmTransfer()
                        router.push(.sendCryptoComplete(viewModel))
                    } label: {
                        Text("Confirm & Send")
                            .customFont(font: .robotoBold, size: .headline)
                            .padding(.vertical, 4)
                            .buttonStyle(.primary)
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
    
    private var warningSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            warningRow(text: "Check your input before sending. Once you send cryptocurrency to this address, it can no longer be canceled.")
            warningRow(text: "Crypto withdrawals take from few minutes up to 12 hours.")
        }
    }
    
    private func warningRow(text: String) -> some View {
        WarningBannerView(text: text, style: .compact)
    }
    
    private var recipientSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Recipient Wallet")
                .customFont(font: .robotoBold, size: .body)
                .foregroundStyle(.primaryText)
            
            HStack(spacing: 8) {
                Text(viewModel.recipientText)
                    .customFont(font: .robotoRegular, size: .body)
                    .foregroundStyle(.primaryText)
                    .lineLimit(2)
                
                Spacer()
                
                Button {
                    viewModel.copyRecipientAddress()
                } label: {
                    Image(.copyIc)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 18, height: 18)
                        .foregroundStyle(.primaryGrayIcons)
                }
            }
            .padding(.all, 10)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.primaryGreenBorder, lineWidth: 1)
            )
        }
    }
    
    
}

#Preview {
    SendCryptoConfirmView(viewModel: SendCryptoViewModel(api: MockApiManager()))
        .environmentObject(Router())
}

