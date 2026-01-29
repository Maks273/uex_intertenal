//
//  LoginView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 24.11.2025.
//

import SwiftUI

struct LoginView: View {
    @EnvironmentObject private var router: Router
    @EnvironmentObject private var windowManager: WindowManager
    @StateObject private var viewModel: LoginViewModel
    private var openedFromEmailConfirmation: Bool
    
    init(viewModel: LoginViewModel, openedFromEmailConfirmation: Bool = true) {
        _viewModel = StateObject(wrappedValue: viewModel)
        self.openedFromEmailConfirmation = openedFromEmailConfirmation
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 30) {
            Button {
                router.pop()
            } label: {
                Image(.backIc)
                    .padding(.leading, 23)
            }
            
            PaddedScrollView(verticalPadding: 0) {
                VStack(alignment: .leading, spacing: 30) {
                    VStack(alignment: .leading, spacing: 10) {
                        Text(openedFromEmailConfirmation ? "EMAIL VERIFIED" : "SIGN IN")
                            .customFont(font: .robotoBold, size: .titleXL)
                            .foregroundStyle(.primaryText)
                            .kerning(1.25)
                        
                        HStack(alignment: .center, spacing: 3) {
                            if openedFromEmailConfirmation {
                                Text("Your email address has been confirmed.\nNow you can log in.")
                            } else {
                                Text("Don’t have an account?")
                                
                                Button {
                                    router.push(.signUpStep1(SignUpViewModel(api: viewModel.api)))
                                } label: {
                                    Text("Sign up")
                                        .underline()
                                }
                                .buttonStyle(.secondary(fontSize: .body))
                                
                                Text("here")
                            }
                        }
                        .customFont()
                        .foregroundStyle(.primaryText)
                    }
                    
                    VStack(alignment: .leading, spacing: 25) {
                        CustomTextField(text: $viewModel.email, placeholder: "Email", isMandatory: true, showError: $viewModel.showEmailError, isEmailField: true, showFormatError: $viewModel.showEmailFormatError)
                        
                        CustomTextField(text: $viewModel.password, placeholder: "Password", isMandatory: true, secureField: true, showError: $viewModel.showPasswordError)
                    }
                    
                    HStack {
                        Spacer()
                        
                        Button {
                            router.push(.forgotPassword(ForgotPasswordViewModel(api: viewModel.api)))
                        } label: {
                            Text("Forgot password?")
                                .buttonStyle(.secondary(fontSize: .body))
                                .underline()
                        }
                    }
                    .padding(.top, -5)
                    
                    AsyncButton {
                        await viewModel.login()
                    } label: {
                        HStack(spacing: 12) {
                            if viewModel.loadingState == .loading {
                                TwoCircleSpinner()
                            }
                            
                            Text("Login")
                        }
                        .buttonStyle(.primary)
                    }
                }
            }
        }
        .gradientBackground()
        .focusCancellable()
        .alert("Error", isPresented: $viewModel.showErrorAlert) {
            Button("OK", role: .cancel) {
                viewModel.errorMessage = nil
            }
        } message: {
            if let errorMessage = viewModel.errorMessage {
                Text(errorMessage)
            }
        }
        .onChange(of: viewModel.errorMessage) { oldValue, newValue in
            viewModel.showErrorAlert = newValue != nil
        }
        .onChange(of: viewModel.loadingState) { oldValue, newValue in
            if newValue == .success {
                if viewModel.requiresTwoFactor, let pendingToken = viewModel.pendingToken {
                    UserDefaults.standard.set(true, forKey: SecurityVerificationViewModel.pendingTwoFactorKey)
                    router.push(.securityVerification(SecurityVerificationViewModel(api: viewModel.api, pendingToken: pendingToken)))
                } else {
                    router.push(.loggedIn(LoggedInViewModel(api: viewModel.api, windowManager: windowManager)))
                }
            }
        }
    }
}

#Preview {
    LoginView(viewModel: LoginViewModel(api: MockApiManager()))
}
