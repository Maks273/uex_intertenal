//
//  SendCryptoVerificationScreen.swift
//  UEXiOS
//


import SwiftUI
import UIKit

private let codeLength = 6

enum SendCryptoVerificationMode: Identifiable {
    case email
    case twoFactor

    var id: String {
        switch self {
        case .email: return "email"
        case .twoFactor: return "twoFactor"
        }
    }

    var title: String {
        switch self {
        case .email: return "Email verification"
        case .twoFactor: return "2-FACTOR AUTHENTICATION"
        }
    }

    var subtitle: String? {
        switch self {
        case .email: return nil
        case .twoFactor: return "Secure your account with 2-step verification"
        }
    }

    var primaryButtonTitle: String {
        switch self {
        case .email: return "Continue"
        case .twoFactor: return "Verify"
        }
    }

    var allowsAlphanumeric: Bool {
        switch self {
        case .email: return true
        case .twoFactor: return false
        }
    }
}

struct SendCryptoVerificationScreen: View {
    let mode: SendCryptoVerificationMode
    let onBack: () -> Void
    let onSubmit: (String) -> Void

    @State private var codes: [String] = Array(repeating: "", count: codeLength)

    private var code: String {
        codes.joined()
    }

    var body: some View {
        NavigationStack {
            GeometryReader { _ in
                ZStack {
                    Image(.background2Ic)
                        .resizable()
                        .scaledToFill()
                        .ignoresSafeArea()

                    VStack(spacing: 0) {
                        UexNavigationView(title: "") {
                            onBack()
                        }
                        .padding(.horizontal, 23)
                        .padding(.top, 8)

                        ScrollView {
                            VStack(alignment: .leading, spacing: 20) {
                                VStack(alignment: .leading, spacing: 8) {
                                    Text(mode.title)
                                        .customFont(font: .robotoBold, size: .titleXL)
                                        .foregroundStyle(.primaryText)
                                        .multilineTextAlignment(.leading)
                                    
                                    if let subtitle = mode.subtitle {
                                        Text(subtitle)
                                            .customFont(font: .robotoRegular, size: .body)
                                            .foregroundStyle(.primaryText)
                                            .multilineTextAlignment(.center)
                                            .padding(.top, 8)
                                    }
                                }
                                instructionView
                                    .padding(.top, mode.subtitle != nil ? 4 : 24)

                                OTPCodeFieldView(
                                    code: Binding(
                                        get: { code },
                                        set: { newValue in
                                            let filtered = filterOTPCode(newValue, alphanumeric: mode.allowsAlphanumeric, maxLength: codeLength)
                                            let chars = Array(filtered).map { String($0) }
                                            codes = (0..<codeLength).map { i in i < chars.count ? chars[i] : "" }
                                        }
                                    ),
                                    allowsAlphanumeric: mode.allowsAlphanumeric,
                                    addKeyboardToolbar: false,
                                    onDone: {
                                        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                                    }
                                )
                                .frame(height: 60)

                                PrimaryActionButton(title: mode.primaryButtonTitle, isDisabled: code.count != codeLength) {
                                    onSubmit(code)
                                }
                                .frame(height: 44)
                                .frame(maxWidth: .infinity)
                                .padding(.top, 24)
                            }
                            .padding(.horizontal, DesignSystem.Spacing.xxl)
                            .padding(.bottom, 40)
                            .padding(.top, 20)
                        }
                        .scrollDismissesKeyboard(.immediately)
                        .frame(maxWidth: .infinity)
                    }
                }
            }
            .ignoresSafeArea(.keyboard, edges: .all)
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Button("Paste") {
                        if let pb = UIPasteboard.general.string, !pb.isEmpty {
                            let filtered = filterOTPCode(pb, alphanumeric: mode.allowsAlphanumeric, maxLength: codeLength)
                            let chars = Array(filtered).map { String($0) }
                            codes = (0..<codeLength).map { i in i < chars.count ? chars[i] : "" }
                        }
                    }
                    .foregroundStyle(.primaryLightBlue)
                    Spacer()
                    Button("Done") {
                        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                    }
                    .foregroundStyle(.primaryLightBlue)
                }
            }
        }
        .onChange(of: mode) { _, _ in
            codes = Array(repeating: "", count: codeLength)
        }
    }

    @ViewBuilder
    private var instructionView: some View {
        switch mode {
        case .email:
            Text("Enter the 6-character verification code sent to your email.")
                .customFont(font: .robotoBold, size: .headline)
                .foregroundStyle(.primaryText)
                .multilineTextAlignment(.leading)
        case .twoFactor:
            VStack(alignment: .leading,spacing: 6) {
                Text("Use the code from the")
                    .customFont(font: .robotoBold, size: .headline)
                    .foregroundStyle(.primaryText)
                HStack {
                    Image(.googleAuthIc)
                    Text("Google Authenticator app:")
                        .customFont(font: .robotoBold, size: .headline)
                        .foregroundStyle(.primaryText)
                }
            }
            .multilineTextAlignment(.center)
        }
    }
}

// MARK: - Preview

#Preview("Email") {
    SendCryptoVerificationScreen(
        mode: .email,
        onBack: { },
        onSubmit: { _ in }
    )
}

#Preview("2FA") {
    SendCryptoVerificationScreen(
        mode: .twoFactor,
        onBack: { },
        onSubmit: { _ in }
    )
}
