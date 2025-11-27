//
//  LoginView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 24.11.2025.
//

import SwiftUI

struct LoginView: View {
    @EnvironmentObject private var router: Router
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
                        CustomTextField(text: $viewModel.email, placeholder: "Email", isMandatory: true)
                        
                        CustomTextField(text: $viewModel.password, placeholder: "Password", isMandatory: true, secureField: true)
                    }
                    
                    HStack {
                        Spacer()
                        
                        Button {
                            router.push(.forgotPassword(ForgotPasswordViewModel()))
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
        .onChange(of: viewModel.loadingState) { oldValue, newValue in
            if newValue == .success {
                router.push(.dashboard(DashboardViewModel(api: viewModel.api)))
            }
        }
    }
}

#Preview {
    LoginView(viewModel: LoginViewModel(api: MockApiManager()))
}
