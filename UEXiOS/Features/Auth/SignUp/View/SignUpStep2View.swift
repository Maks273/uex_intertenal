//
//  SignUpStep2View.swift
//  UEXiOS
//
//  Created by Maks Paidych on 24.11.2025.
//

import SwiftUI

struct SignUpStep2View: View {
    @Environment(\.openURL) private var openURL
    @EnvironmentObject private var router: Router
    @EnvironmentObject private var windowManager: WindowManager
    @StateObject private var viewModel: SignUpViewModel

    init(viewModel: SignUpViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 30) {
            UexNavigationView(title: "") {
                router.pop()
            }
            .padding(.horizontal, 23)
            
            PaddedScrollView(ignoresSafeArea: false, verticalPadding: 0) {
                VStack(alignment: .leading, spacing: 30) {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("CREATE ACCOUNT")
                            .customFont(font: .robotoBold, size: .titleXL)
                            .foregroundStyle(.primaryText)
                            .kerning(1.25)
                        
                        HStack(alignment: .center, spacing: 3) {
                            Text("Already have an account?")
                            
                            Button {
                                router.popToRoot()
                                router.push(.login(LoginViewModel(api: viewModel.api), false))
                            } label: {
                                Text("Sign in")
                                    .underline()
                            }
                            .buttonStyle(.secondary(fontSize: .body))
                            
                            Text("here")
                        }
                        .customFont()
                        .foregroundStyle(.primaryText)
                    }
                    
                    VStack(alignment: .leading, spacing: 25) {
                        CustomTextField(text: $viewModel.password, placeholder: "Password", isMandatory: true, secureField: true, showError: $viewModel.showPasswordError)
                            .onChange(of: viewModel.password) { _, _ in
                                viewModel.clearPasswordMismatchError()
                            }
                        
                        VStack(alignment: .leading, spacing: 5) {
                            CustomTextField(text: $viewModel.confirmPassword, placeholder: "Confirm new password", isMandatory: true, secureField: true, showError: $viewModel.showConfirmPasswordError)
                                .onChange(of: viewModel.confirmPassword) { _, _ in
                                    viewModel.clearPasswordMismatchError()
                                }
                            
                            if viewModel.showConfirmPasswordMismatchError {
                                Text("Passwords do not match")
                                    .customFont(font: .robotoRegular, size: .footnote)
                                    .foregroundStyle(.primaryRed)
                                    .padding(.leading, 20)
                            }
                        }
                    }
                    .padding(.bottom, 20)
                    
                    HStack(alignment: .center, spacing: 15) {
                        Button {
                            viewModel.isTermsAccepted.toggle()
                        } label: {
                            Image(viewModel.isTermsAccepted ? .checkboxSelectedIc : .checkBoxIc)
                        }
                        .buttonStyle(.plain)
                        
                        VStack(alignment: .leading,spacing: 0) {
                            Text("I have read and accepted the terms of the UEXAPP")
                                .customFont(font: .robotoRegular, size: .footnote)
                                .foregroundStyle(.primaryText)
                                .fixedSize(horizontal: false, vertical: true)
                            HStack {
                                Button {
                                    if let url = URL(string: "https://uex.us/privacy-policy") {
                                        openURL(url)
                                    }
                                } label: {
                                    Text("Privacy Policy")
                                        .customFont(font: .robotoRegular, size: .footnote)
                                        .foregroundStyle(.secondaryButtonText)
                                        .underline()
                                        .baselineOffset(0)
                                }
                                .buttonStyle(.plain)
                                
                                Spacer()
                            }
                        }
                    }
                    
                    AsyncButton {
                        Task {
                            if viewModel.canSubmitStep2() {
                                let success = await viewModel.register()
                                if success {
                                    await MainActor.run {
                                        if viewModel.registrationDidLogIn {
                                            if viewModel.registrationRequiresTwoFactor, let pendingToken = viewModel.registrationPendingToken {
                                                viewModel.registrationRequiresTwoFactor = false
                                                viewModel.registrationPendingToken = nil
                                                UserDefaults.standard.set(true, forKey: SecurityVerificationViewModel.pendingTwoFactorKey)
                                                router.popToRoot()
                                                router.push(.securityVerification(SecurityVerificationViewModel(api: viewModel.api, pendingToken: pendingToken)))
                                            } else {
                                                router.popToRoot()
                                                windowManager.currentWindow = .loading
                                            }
                                        } else {
                                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                                router.popToRoot()
                                                router.push(.login(LoginViewModel(api: viewModel.api, prefilledEmail: viewModel.email, prefilledPassword: viewModel.password), false))
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    } label: {
                        HStack(spacing: 12) {
                            if viewModel.loadingState == .loading {
                                PrimaryButtonSpinner()
                            }
                            
                            Text("Continue")
                        }
                        .buttonStyle(.primary, isDisabled: !viewModel.isTermsAccepted)
                    }
                    .disabled(!viewModel.isTermsAccepted)
                }
            }
        }
        .gradientBackground()
        .focusCancellable()
        .toastable()
        .onChange(of: viewModel.loadingState) { _, newValue in
            if newValue == .failure, let message = viewModel.lastRegistrationErrorMessage {
                viewModel.lastRegistrationErrorMessage = nil
                DispatchQueue.main.async {
                    ToastManager.shared.show(type: .error, message: message)
                }
            }
        }
    }
}

#Preview {
    SignUpStep2View(viewModel: SignUpViewModel(api: MockApiManager()))
        .environmentObject(Router())
        .environmentObject(WindowManager())
}
