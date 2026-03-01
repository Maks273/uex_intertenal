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
    @State private var verificationMode: SendCryptoVerificationMode? = nil
    @State private var pendingEmailCode: String = ""

    init(viewModel: SendCryptoViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    var body: some View {
        ZStack(alignment: .top) {
            VStack(alignment: .center, spacing: 16) {
                UexNavigationView(title: "Confirm Your Transfer") {
                    router.pop()
                }
                .padding(.horizontal, 23)

                PaddedScrollView(verticalPadding: 0, horizontalPadding: 23) {
                    VStack(alignment: .leading, spacing: 16) {
                        warningSection

                        recipientSection

                        KeyValueListView(backgroundColor: .clear) {
                            KeyValueRowView(title: "Network", value: viewModel.selectedNetworkDisplayName)
                            KeyValueRowView(title: "Transfer Amount", value: viewModel.transferAmountText)
                            KeyValueRowView(title: "Fee", value: viewModel.totalFeeText)
                            KeyValueRowView(
                                title: "Total",
                                value: viewModel.totalAmountText,
                                titleColor: .primaryLightBlue,
                                valueColor: .primaryLightBlue,
                                showsDivider: false,
                                isHighlighted: true
                            )
                            .padding(.horizontal, -10)
                        }

                        Button {
                            verificationMode = .email
                            Task { await viewModel.requestEmailCode() }
                        } label: {
                            Group {
                                if viewModel.isCreating {
                                    ProgressView()
                                        .progressViewStyle(CircularProgressViewStyle(tint: .primaryButtonText))
                                } else {
                                    Text("Confirm & Send")
                                        .customFont(font: .robotoBold, size: .headline)
                                        .padding(.vertical, 4)
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .buttonStyle(.primary)
                        }
                        .disabled(!viewModel.isReviewEnabled || viewModel.isCreating)
                        .opacity(viewModel.isReviewEnabled && !viewModel.isCreating ? 1 : 0.6)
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
        }
        .fullScreenCover(item: $verificationMode) { mode in
            SendCryptoVerificationScreen(
                mode: mode,
                onBack: { verificationMode = nil },
                onSubmit: { code in
                    switch mode {
                    case .email:
                        pendingEmailCode = code
                        verificationMode = .twoFactor
                    case .twoFactor:
                        verificationMode = nil
                        Task {
                            let success = await viewModel.createWithdrawal(
                                oneTimePassword: code,
                                code: pendingEmailCode
                            )
                            if success {
                                ToastManager.shared.show(type: .success, message: "Transfer completed successfully")
                                router.push(.sendCryptoComplete(viewModel))
                            }
                        }
                    }
                }
            )
        }
        .toastable()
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
                .padding(.horizontal, 10)
            
            HStack(spacing: 8) {
                Text(viewModel.recipientText)
                    .customFont(font: .robotoRegular, size: .body)
                    .foregroundStyle(.primaryText)
                    .lineLimit(2)
                    .padding(10)
                
                Spacer()
                
                Button {
                    viewModel.copyRecipientAddress()
                } label: {
                    Image(.copyIc)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 18, height: 18)
                        .foregroundStyle(.primaryGrayIcons)
                        .frame(minWidth: 44, minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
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

