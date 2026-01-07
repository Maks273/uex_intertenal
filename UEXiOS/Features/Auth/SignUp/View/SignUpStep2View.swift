//
//  SignUpStep2View.swift
//  UEXiOS
//
//  Created by Maks Paidych on 24.11.2025.
//

import SwiftUI

struct SignUpStep2View: View {
    @EnvironmentObject private var router: Router
    @StateObject private var viewModel: SignUpViewModel
    @State private var showPasswordError = false
    @State private var showConfirmPasswordError = false
    @State private var isTermsAccepted = false
    
    init(viewModel: SignUpViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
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
                        Text("CREATE ACCOUNT")
                            .customFont(font: .robotoBold, size: .titleXL)
                            .foregroundStyle(.primaryText)
                            .kerning(1.25)
                        
                        HStack(alignment: .center, spacing: 3) {
                            Text("Already have an account?")
                            
                            Button {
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
                        CustomTextField(text: $viewModel.password, placeholder: "Password", isMandatory: true, secureField: true, showError: $showPasswordError)
                        
                        CustomTextField(text: $viewModel.confirmPassword, placeholder: "Confirm new password", isMandatory: true, secureField: true, showError: $showConfirmPasswordError)
                    }
                    .padding(.bottom, 20)
                    
                    HStack(alignment: .center, spacing: 15) {
                        Button {
                            isTermsAccepted.toggle()
                        } label: {
                            Image(isTermsAccepted ? .checkboxSelectedIc : .checkBoxIc)
                        }
                        .buttonStyle(.plain)
                        
                        HStack(spacing: 0) {
                            Text("I have read and accepted the terms of the UEXAPP ")
                                .customFont(font: .robotoRegular, size: .footnote)
                                .foregroundStyle(.primaryText)
                            
                            Button {
                                // TODO: Open Privacy Policy link
                            } label: {
                                Text("Privacy Policy")
                                    .customFont(font: .robotoRegular, size: .footnote)
                                    .foregroundStyle(.secondaryButtonText)
                                    .underline()
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    
                    Button {
                        guard isTermsAccepted else { return }
                        
                        var hasError = false
                        
                        if viewModel.password.isEmpty {
                            showPasswordError = true
                            hasError = true
                        }
                        
                        if viewModel.confirmPassword.isEmpty {
                            showConfirmPasswordError = true
                            hasError = true
                        }
                        
                        if !hasError {
                            // TODO: Implement continue logic
                        }
                    } label: {
                        Text("Continue")
                            .buttonStyle(.primary, isDisabled: !isTermsAccepted)
                    }
                    .disabled(!isTermsAccepted)
                }
            }
        }
        .gradientBackground()
        .focusCancellable()
    }
}

#Preview {
    SignUpStep2View(viewModel: SignUpViewModel(api: MockApiManager()))
}
