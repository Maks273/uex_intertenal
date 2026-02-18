//
//  TwoFactorWithdrawOverlay.swift
//  UEXiOS
//
//  Two-factor (Google Authenticator) overlay for fiat withdrawal confirmation.
//  Reuses the same pattern as ConfirmationBottomSheet: blur + dark overlay + bottom card.
//

import SwiftUI

private let twoFactorCodeLength = 6

struct TwoFactorWithdrawOverlay: View {
    let onCancel: () -> Void
    let onVerifyAndConfirm: (String) -> Void

    @State private var twoFactorCodes: [String] = Array(repeating: "", count: twoFactorCodeLength)
    @State private var keyboardHeight: CGFloat = 0

    private var twoFactorCode: String {
        twoFactorCodes.joined()
    }

    var body: some View {
        let screenBounds = UIScreen.main.bounds
        GeometryReader { geometry in
            ZStack {
                VisualEffectView(effect: UIBlurEffect(style: .systemUltraThinMaterial))
                    .frame(width: max(geometry.size.width, screenBounds.width),
                           height: max(geometry.size.height, screenBounds.height))
                    .position(x: screenBounds.midX, y: screenBounds.midY)
                    .overlay(Color.black.opacity(0.35))
                    .onTapGesture {
                        onCancel()
                    }

                VStack {
                    Spacer()

                    VStack(spacing: 20) {
                        Text("TWO-FACTOR AUTHENTICATION")
                            .customFont(font: .robotoBold, size: .title2)
                            .foregroundStyle(.primaryText)
                            .kerning(1.2)
                            .multilineTextAlignment(.center)

                        HStack(spacing: 6) {
                            Text("Use the code from the")
                                .customFont(font: .robotoRegular, size: .body)
                                .foregroundStyle(.primaryText)
                            Image(.googleAuthIc)
                            Text("Google Authenticator app:")
                                .customFont(font: .robotoBold, size: .body)
                                .foregroundStyle(.primaryText)
                        }
                        .multilineTextAlignment(.center)

                        OTPCodeFieldView(
                            code: Binding(
                                get: { twoFactorCode },
                                set: { newValue in
                                    let filtered = filterOTPCode(newValue, alphanumeric: false, maxLength: twoFactorCodeLength)
                                    let chars = Array(filtered).map { String($0) }
                                    twoFactorCodes = (0..<twoFactorCodeLength).map { i in i < chars.count ? chars[i] : "" }
                                }
                            ),
                            allowsAlphanumeric: false,
                            onDone: {
                                UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                            }
                        )
                        .padding(.vertical, 8)

                        HStack(spacing: 12) {
                            SecondaryActionButton(title: "Cancel", showsBorder: false) {
                                onCancel()
                            }
                            .frame(height: 44)

                            PrimaryActionButton(title: "Verify & Confirm", isDisabled: twoFactorCode.count != twoFactorCodeLength) {
                                onVerifyAndConfirm(twoFactorCode)
                            }
                            .frame(height: 44)
                        }
                        .padding(.top, 8)
                    }
                    .padding(.horizontal, DesignSystem.Spacing.xxl)
                    .padding(.top, 24)
                    .padding(.bottom, 40)
                    .frame(maxWidth: .infinity)
                    .background(Color.primaryBackground)
                    .clipShape(RoundedCorner(radius: 25, corners: [.topLeft, .topRight]))
                }
                .padding(.bottom, keyboardHeight)
                .animation(.easeOut(duration: 0.25), value: keyboardHeight)
            }
            .frame(width: max(geometry.size.width, screenBounds.width),
                   height: max(geometry.size.height, screenBounds.height))
        }
        .ignoresSafeArea()
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillShowNotification)) { notification in
            guard let frame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else { return }
            keyboardHeight = frame.height - 20
        }
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)) { _ in
            keyboardHeight = 0
        }
    }
}
