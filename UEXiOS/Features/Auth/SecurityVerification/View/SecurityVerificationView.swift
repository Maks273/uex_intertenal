//
//  SecurityVerificationView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 24.11.2025.
//

import SwiftUI
import UIKit

struct SecurityVerificationView: View {
    @EnvironmentObject private var router: Router
    @EnvironmentObject private var windowManager: WindowManager
    @Environment(\.hasKeyboardDoneToolbarHost) private var hasKeyboardDoneToolbarHost
    @StateObject private var viewModel: SecurityVerificationViewModel
    private let boxAmount: Int = 6
    
    init(viewModel: SecurityVerificationViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 30) {
                Button {
                    viewModel.cancelVerification()
                } label: {
                    Image(.backIc)
                        .padding(.leading, 23)
                }
                
                PaddedScrollView(verticalPadding: 0) {
                    VStack(alignment: .leading, spacing: 30) {
                        Text("SECURITY VERIFICATION")
                            .customFont(font: .robotoBold, size: .titleXL)
                            .foregroundStyle(.primaryText)
                            .kerning(1.25)
                        
                        VStack(alignment: .leading, spacing: 5) {
                            Text("Use the code from the")
                            
                            HStack(alignment: .center, spacing: 8) {
                                Image(.googleAuthIc)
                                
                                Text("Google Authenticator app:")
                            }
                            
                        }
                        .customFont(font: .robotoBold, size: .body)
                        .foregroundStyle(.primaryText)
                        
                        OTPCodeFieldView(
                            code: Binding(
                                get: { viewModel.code },
                                set: { newValue in
                                    let filtered = filterOTPCode(newValue, alphanumeric: false, maxLength: boxAmount)
                                    viewModel.setCode(filtered)
                                }
                            ),
                            allowsAlphanumeric: false,
                            onDone: {
                                if !hasKeyboardDoneToolbarHost {
                                    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                                }
                            }
                        )
                        .onChange(of: viewModel.code) { _, newValue in
                            if newValue.count == 6 {
                                Task {
                                    await viewModel.verifyCode()
                                }
                            }
                        }
                        
                        AsyncButton {
                            _ = await viewModel.verifyCode()
                        } label: {
                            HStack(spacing: 12) {
                                if viewModel.loadingState == .loading {
                                    PrimaryButtonSpinner()
                                }
                                
                                Text("Continue")
                            }
                            .buttonStyle(.primary, isDisabled: viewModel.code.count != boxAmount)
                        }
                        .disabled(viewModel.code.count != boxAmount)
                }
            }
        }
        .gradientBackground()
        .onChange(of: viewModel.shouldNavigateToSignIn) { _, newValue in
            if newValue {
                router.popToRoot()
                router.push(.login(LoginViewModel(api: viewModel.api), false))
            }
        }
        .onChange(of: viewModel.shouldNavigateToDashboard) { _, newValue in
            if newValue {
                router.popToRoot()
                windowManager.currentWindow = .loading
            }
        }
        .toastable()
    }
}

#Preview {
    SecurityVerificationView(viewModel: SecurityVerificationViewModel(api: MockApiManager(), pendingToken: "token"))
}
