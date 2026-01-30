//
//  AccountSecurityViews.swift
//  UEXiOS
//
//  Created by Maks Paidych on 2026-01-30.
//

import SwiftUI

struct TwoFactorSettingsView: View {
    @EnvironmentObject private var router: Router
    @StateObject private var viewModel: TwoFactorSettingsViewModel

    init(viewModel: TwoFactorSettingsViewModel = TwoFactorSettingsViewModel()) {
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
                    UexNavigationView(title: "2-factor Authentication") {
                        router.pop()
                    }

                    PaddedScrollView(verticalPadding: 0, horizontalPadding: 20) {
                        VStack(alignment: .leading, spacing: 16) {
                            Text("2-FACTOR AUTHENTICATION")
                                .customFont(font: .robotoBold, size: .titleXL)
                                .foregroundStyle(.primaryText)
                                .kerning(1.2)

                            Text("Secure your account with 2-step verification")
                                .customFont(font: .robotoRegular, size: .body)
                                .foregroundStyle(.secondaryText)

                            SelectionFieldView(
                                title: "2-factor Authentication:",
                                value: viewModel.selectedMethod.title,
                                placeholder: "",
                                variant: .large
                            ) {
                                viewModel.isMethodSheetPresented = true
                            }

                            Button {
                                viewModel.requireTransactions.toggle()
                            } label: {
                                HStack(spacing: 12) {
                                    Image(viewModel.requireTransactions ? .checkboxSelectedIc : .checkBoxIc)
                                    Text("Require 2FA for transactions")
                                        .customFont(font: .robotoRegular, size: .body)
                                        .foregroundStyle(.primaryText)
                                }
                            }
                            .buttonStyle(.plain)

                            HStack(spacing: 12) {
                                SecondaryActionButton(title: "Cancel", showsBorder: false) {
                                    router.pop()
                                }
                                .frame(height: 44)

                                PrimaryActionButton(title: "Submit") {
                                    if viewModel.selectedMethod == .googleAuthenticator {
                                        router.push(.accountTwoFactorQRCode)
                                    } else {
                                        router.pop()
                                    }
                                }
                                .frame(height: 44)
                            }
                            .padding(.top, 20)
                        }
                        .padding(.top, 16)
                    }
                    .frame(height: geometry.size.height, alignment: .top)
                }
            }
            .overlay {
                if viewModel.isMethodSheetPresented {
                    TwoFactorMethodSheet(selectedMethod: $viewModel.selectedMethod) {
                        viewModel.isMethodSheetPresented = false
                    }
                }
            }
        }
        .navigationBarHidden(true)
    }
}

struct TwoFactorMethodSheet: View {
    @Binding var selectedMethod: TwoFactorMethod
    let onClose: () -> Void

    var body: some View {
        ZStack {
            VisualEffectView(effect: UIBlurEffect(style: .systemUltraThinMaterial))
                .ignoresSafeArea()
                .overlay(Color.black.opacity(0.35))
                .onTapGesture(perform: onClose)

            VStack {
                Spacer()

                VStack(spacing: 0) {
                    HStack {
                        Text("Security confirmation method")
                            .customFont(font: .robotoBold, size: .headline)
                            .foregroundStyle(.primaryText)

                        Spacer()

                        Button(action: onClose) {
                            Image(systemName: "xmark")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundStyle(.secondaryText)
                                .padding(10)
                                .background(Color.white.opacity(0.1))
                                .clipShape(Circle())
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                    .padding(.bottom, 12)

                    VStack(spacing: 0) {
                        ForEach(TwoFactorMethod.allCases) { method in
                            Button {
                                selectedMethod = method
                                onClose()
                            } label: {
                                HStack {
                                    Text(method.title)
                                        .customFont(font: .robotoRegular, size: .body)
                                        .foregroundStyle(.primaryText)

                                    Spacer()

                                    if selectedMethod == method {
                                        Image(systemName: "checkmark")
                                            .foregroundStyle(.primaryGreen)
                                    }
                                }
                                .padding(.horizontal, 20)
                                .padding(.vertical, 16)
                                .background(Color.white.opacity(0.02))
                            }
                            .buttonStyle(.plain)

                            if method != TwoFactorMethod.allCases.last {
                                Divider()
                                    .background(Color.white.opacity(0.08))
                            }
                        }
                    }
                    .background(Color.primaryBackground)
                }
                .background(Color.primaryBackground)
                .clipShape(RoundedCorner(radius: 24, corners: [.topLeft, .topRight]))
                .padding(.bottom, 8)
            }
        }
    }
}

struct TwoFactorQRCodeView: View {
    @EnvironmentObject private var router: Router

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .top) {
                Image(.background2Ic)
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()

                VStack(spacing: 16) {
                    UexNavigationView(title: "2-factor Authentication") {
                        router.pop()
                    }

                    PaddedScrollView(verticalPadding: 0, horizontalPadding: 20) {
                        VStack(spacing: 20) {
                            Text("Scan QR Code with Google Authenticator App")
                                .customFont(font: .robotoBold, size: .headline)
                                .foregroundStyle(.primaryText)

                            Image(systemName: "qrcode")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 160, height: 160)
                                .padding(16)
                                .background(Color.white)
                                .clipShape(RoundedRectangle(cornerRadius: 16))

                            HStack(spacing: 10) {
                                Image(systemName: "exclamationmark.circle.fill")
                                    .foregroundStyle(.primaryGreen)
                                Text("Set up your Google Authenticator app before continuing.\nYou will be unable to verify otherwise.")
                                    .customFont(font: .robotoRegular, size: .footnote)
                                    .foregroundStyle(.primaryText)
                            }
                            .padding(.vertical, 12)
                            .padding(.horizontal, 16)
                            .background(Color.white.opacity(0.08))
                            .clipShape(RoundedRectangle(cornerRadius: 12))

                            HStack(spacing: 12) {
                                SecondaryActionButton(title: "Back", showsBorder: false) {
                                    router.pop()
                                }
                                .frame(height: 44)

                                PrimaryActionButton(title: "Next", systemImageName: "chevron.right") {
                                    router.push(.accountTwoFactorVerifyCode(TwoFactorVerificationViewModel()))
                                }
                                .frame(height: 44)
                            }
                            .padding(.top, 8)
                        }
                        .padding(.top, 16)
                    }
                    .frame(height: geometry.size.height, alignment: .top)
                }
            }
        }
        .navigationBarHidden(true)
    }
}

struct TwoFactorVerifyCodeView: View {
    @EnvironmentObject private var router: Router
    @StateObject private var viewModel: TwoFactorVerificationViewModel
    private let boxAmount = 6

    init(viewModel: TwoFactorVerificationViewModel = TwoFactorVerificationViewModel()) {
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
                    UexNavigationView(title: "2-factor Authentication") {
                        router.pop()
                    }

                    PaddedScrollView(verticalPadding: 0, horizontalPadding: 20) {
                        VStack(alignment: .leading, spacing: 20) {
                            Text("2-FACTOR AUTHENTICATION")
                                .customFont(font: .robotoBold, size: .titleXL)
                                .foregroundStyle(.primaryText)
                                .kerning(1.2)

                            VStack(alignment: .leading, spacing: 6) {
                                Text("Use the code from the")
                                    .customFont(font: .robotoBold, size: .body)
                                    .foregroundStyle(.primaryText)

                                HStack(spacing: 8) {
                                    Image(.googleAuthIc)
                                    Text("Google Authenticator app:")
                                        .customFont(font: .robotoBold, size: .body)
                                        .foregroundStyle(.primaryText)
                                }
                            }

                            HStack(spacing: 12) {
                                ForEach(0..<boxAmount, id: \.self) { index in
                                    VerficationTextField(
                                        text: $viewModel.codes[index],
                                        isFirstResponder: viewModel.isFirstResponders[index],
                                        onChanged: { _ in
                                            viewModel.changeFirstResponder(index + 1)
                                        },
                                        onDelete: {
                                            viewModel.changeFirstResponder(index - 1)
                                        }
                                    )
                                    .frame(
                                        width: max(0, CGFloat(geometry.size.width / CGFloat(boxAmount)) - 19),
                                        height: max(0, CGFloat(geometry.size.width / CGFloat(boxAmount)) - 19)
                                    )
                                }
                            }

                            Button {
                                viewModel.rememberDevice.toggle()
                            } label: {
                                HStack(spacing: 10) {
                                    Image(viewModel.rememberDevice ? .checkboxSelectedIc : .checkBoxIc)
                                    Text("Remember me in this browser for 1 week")
                                        .customFont(font: .robotoRegular, size: .footnote)
                                        .foregroundStyle(.primaryText)
                                }
                            }
                            .buttonStyle(.plain)

                            HStack(spacing: 12) {
                                SecondaryActionButton(title: "Back", showsBorder: false) {
                                    router.pop()
                                }
                                .frame(height: 44)

                                PrimaryActionButton(title: "Verify", isDisabled: viewModel.code.count != boxAmount) {
                                    router.pop()
                                }
                                .frame(height: 44)
                            }
                            .padding(.top, 8)
                        }
                        .padding(.top, 16)
                    }
                    .frame(height: geometry.size.height, alignment: .top)
                }
            }
        }
        .navigationBarHidden(true)
    }
}

#Preview("2FA Settings") {
    TwoFactorSettingsView()
        .environmentObject(Router())
}

#Preview("2FA QR Code") {
    TwoFactorQRCodeView()
        .environmentObject(Router())
}

#Preview("2FA Verify Code") {
    TwoFactorVerifyCodeView()
        .environmentObject(Router())
}
