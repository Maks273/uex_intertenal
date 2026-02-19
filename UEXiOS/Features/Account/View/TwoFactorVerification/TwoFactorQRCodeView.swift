//
//  TwoFactorQRCodeView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 04.02.2026.
//

import SwiftUI
import UIKit


struct TwoFactorQRCodeView: View {
    @EnvironmentObject private var router: Router
    @StateObject private var viewModel: TwoFactorSetupViewModel

    init(viewModel: TwoFactorSetupViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .top) {
                Image(.background2Ic)
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()

                VStack(spacing: 16) {
                    if viewModel.canDismiss {
                        UexNavigationView(title: "") {
                            router.pop()
                        }
                        .padding(.horizontal, 23)
                    } else {
                        HStack {
                            Color.clear
                                .frame(width: 36, height: 36)
                            Spacer()
                            Text("")
                                .customFont(font: .robotoBold, size: .title2)
                                .foregroundStyle(.primaryText)
                            Spacer()
                            Color.clear
                                .frame(width: 36, height: 36)
                        }
                        .padding(.horizontal, 23)
                    }

                    PaddedScrollView(verticalPadding: 0, horizontalPadding: 20) {
                        VStack(spacing: 20) {
                            Text("Scan QR Code with Google Authenticator App")
                                .customFont(font: .robotoBold, size: .headline)
                                .foregroundStyle(.primaryText)

                            if let qrText = viewModel.qrText, !qrText.isEmpty {
                                QRCodeView(address: qrText)
                                    .frame(width: 200, height: 200)
                            } else {
                                TwoCircleSpinner(
                                    size: 48,
                                    lineWidth: 8,
                                    bgColor: .gray.opacity(0.3),
                                    highlightColor: .blue
                                )
                                    .frame(width: 200, height: 200)
                            }

                            if let secret = viewModel.secret, !secret.isEmpty {
                                VStack(spacing: 12) {
                                    Text("Or manually enter this key:")
                                        .customFont(font: .robotoRegular, size: .headline)
                                        .foregroundStyle(.primaryText)
                                        .multilineTextAlignment(.center)

                                    HStack(spacing: 12) {
                                        Text(secret)
                                            .customFont(font: .robotoRegular, size: .headline)
                                            .foregroundStyle(.primaryText)
                                            .lineLimit(1)
                                            .minimumScaleFactor(0.6)
                                            .truncationMode(.middle)

                                        Spacer(minLength: 0)

                                        Button {
                                            UIPasteboard.general.string = secret
                                            ToastManager.shared.show(type: .success, message: "Copied to clipboard")
                                        } label: {
                                            Text("Copy")
                                                .customFont(font: .robotoBold, size: .headline)
                                                .foregroundStyle(.primaryText)
                                                .padding(.horizontal, 18)
                                                .padding(.vertical, 10)
                                                .background(Color.primaryBlue)
                                                .clipShape(Capsule())
                                        }
                                        .buttonStyle(.plain)
                                    }
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 10)
                                    .background(Color.white.opacity(0.08))
                                    .clipShape(RoundedRectangle(cornerRadius: 16))
                                    .overlay {
                                        RoundedRectangle(cornerRadius: 16)
                                            .stroke(Color.white.opacity(0.10), lineWidth: 1)
                                    }
                                }
                            }

                            HStack(spacing: 10) {
                                Image(systemName: "exclamationmark.circle.fill")
                                    .resizable()
                                    .foregroundColor(.white.opacity(0.65))
                                    .frame(width: 30, height: 30)
                                    .scaledToFill()
                                    .padding(.leading, 10)
                                
                                Text("Set up your Google Authenticator app before continuing.\nYou will be unable to verify otherwise.")
                                    .customFont(font: .robotoRegular, size: .footnote)
                                    .foregroundStyle(.primaryText)
                                    .padding(.trailing, 16)
                                    .frame(maxWidth: .infinity)
                                    .multilineTextAlignment(.leading)
                            }
                            .padding(.vertical, 12)
                            .background(Color.white.opacity(0.08))
                            .clipShape(RoundedRectangle(cornerRadius: 12))

                            HStack(spacing: 12) {
                                if viewModel.canDismiss {
                                    SecondaryActionButton(title: "Back", showsBorder: false) {
                                        router.pop()
                                    }
                                    .frame(height: 44)
                                }

                                Spacer(minLength: viewModel.canDismiss ? 100 : 0)
                                
                                PrimaryActionButton(title: "Next", systemImageName: "chevron.right") {
                                    router.push(
                                        .accountTwoFactorVerifyCode(
                                            TwoFactorVerificationViewModel(
                                                api: APIManager(),
                                                accountViewModel: viewModel.accountViewModel,
                                                purpose: .enable,
                                                canDismiss: viewModel.canDismiss
                                            )
                                        )
                                    )
                                }
                                .frame(height: 44)
                            }
                            .padding(.top, 8)
                        }
                        .padding(.top, 16)
                    }
                    .frame(height: geometry.size.height, alignment: .top)
                }
                .toastable()
            }
        }
        .task {
            await viewModel.loadSecret()
        }
        .navigationBarHidden(true)
        .toastable()
    }
}

