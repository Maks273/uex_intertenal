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
            
            PaddedScrollView(verticalPadding: 0, horizontalPadding: 23) {
                VStack(alignment: .leading, spacing: 16) {
                    warningSection
                    
                    recipientSection
                    
                    VStack(alignment: .leading, spacing: 10) {
                        infoRow(title: "Network", value: viewModel.selectedNetworkDisplayName)
                        infoRow(title: "Transfer Amount", value: viewModel.transferAmountText)
                        infoRow(title: "Fee", value: viewModel.feeText)
                        infoRow(title: "Total", value: viewModel.totalAmountText, isTotal: true)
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
        HStack(alignment: .center, spacing: 10) {
            Circle()
                .fill(Color.primaryYellow)
                .frame(width: 20, height: 20)
                .overlay(
                    Image(systemName: "exclamationmark")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(Color.black.opacity(0.8))
                )
            
            Text(text)
                .customFont(font: .robotoRegular, size: .body)
                .foregroundStyle(.primaryText)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 14)
        .background(Color.primaryYellow.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 12))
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
                    .stroke(Color.primaryGreenBorder.opacity(0.1), lineWidth: 1)
            )
        }
    }
    
    private func infoRow(title: String, value: String, isTotal: Bool = false) -> some View {
        VStack(spacing: 5) {
            HStack(spacing: 8) {
                Text(title)
                    .customFont(font: .robotoBold, size: .headline)
                    .foregroundStyle(isTotal ? .primaryLightBlue : .primaryText)
                
                Spacer()
                
                Text(value)
                    .customFont(font: .robotoRegular, size: .headline)
                    .foregroundStyle(isTotal ? .primaryLightBlue : .primaryText)
            }
            .padding(.vertical, isTotal ? 15 : 0)
            .padding(.horizontal, isTotal ? 12 : 0)
            .background(isTotal ? Color.white.opacity(0.1) : Color.clear)
            .clipShape(RoundedRectangle(cornerRadius: 10))
            if !isTotal {
                Rectangle()
                    .frame(height: 1)
                    .foregroundColor(Color.primaryGreenBorder.opacity(0.1))
            }
        }
    }
}

#Preview {
    SendCryptoConfirmView(viewModel: SendCryptoViewModel(api: MockApiManager()))
        .environmentObject(Router())
}

