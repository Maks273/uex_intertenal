//
//  TwoFactorVerifyCodeView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 04.02.2026.
//

import SwiftUI


struct TwoFactorVerifyCodeView: View {
    @EnvironmentObject private var router: Router
    @StateObject private var viewModel: TwoFactorVerificationViewModel
    private let boxAmount = 6

    init(viewModel: TwoFactorVerificationViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    private func dismissKeyboardAndPop() {
        viewModel.hideKeyboard()
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        router.pop()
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
                            dismissKeyboardAndPop()
                        }
                        .padding(.horizontal, 23)
                    } else {
                        HStack {
                            Color.clear.frame(width: 36, height: 36)
                            Spacer()
                            Text("")
                                .customFont(font: .robotoBold, size: .title2)
                                .foregroundStyle(.primaryText)
                            Spacer()
                            Color.clear.frame(width: 36, height: 36)
                        }
                        .padding(.horizontal, 23)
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

                            OTPCodeFieldView(
                                code: Binding(
                                    get: { viewModel.code },
                                    set: { newValue in
                                        let filtered = filterOTPCode(newValue, alphanumeric: false, maxLength: boxAmount)
                                        viewModel.setCodes(Array(filtered.map { String($0) }))
                                    }
                                ),
                                allowsAlphanumeric: false,
                                onDone: { }
                            )
/*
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
*/
                            HStack(spacing: 12) {
                                if viewModel.canDismiss {
                                    SecondaryActionButton(title: "Back", showsBorder: false) {
                                        dismissKeyboardAndPop()
                                    }
                                    .frame(height: 44)
                                }

                                PrimaryActionButton(title: "Verify", isDisabled: viewModel.code.count != boxAmount) {
                                    Task {
                                        let ok = await viewModel.submit()
                                        if ok {
                                            await MainActor.run {
                                                UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                                            }
                                            router.pop(count: viewModel.popCountOnSuccess)
                                        }
                                    }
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
        .toastable()
        .onDisappear {
            viewModel.hideKeyboard()
            UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        }
    }
}
