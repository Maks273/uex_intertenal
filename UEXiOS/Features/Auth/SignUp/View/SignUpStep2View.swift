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
    
    init(viewModel: SignUpViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 30) {
            UexNavigationView(title: "") {
                router.pop()
            }
            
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
                                    // TODO: Open Privacy Policy link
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
                        if viewModel.canSubmitStep2() {
                            _ = await viewModel.register()
                        }
                    } label: {
                        HStack(spacing: 12) {
                            if viewModel.loadingState == .loading {
                                TwoCircleSpinner()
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
        .alert("Error", isPresented: $viewModel.showErrorAlert) {
            Button("OK", role: .cancel) {
                viewModel.errorMessage = nil
            }
        } message: {
            if let errorMessage = viewModel.errorMessage {
                Text(errorMessage)
            }
        }
        .alert("Success", isPresented: $viewModel.showSuccessAlert) {
            Button("OK", role: .cancel) {
                viewModel.successMessage = nil
                router.push(.login(LoginViewModel(api: viewModel.api), false))
            }
        } message: {
            if let successMessage = viewModel.successMessage {
                Text(successMessage)
            }
        }
        .alert("Request timed out", isPresented: $viewModel.showTimeoutAlert) {
            Button("Sign In") {
                viewModel.timeoutMessage = nil
                router.push(.login(LoginViewModel(api: viewModel.api), false))
            }
            Button("OK", role: .cancel) {
                viewModel.timeoutMessage = nil
            }
        } message: {
            if let timeoutMessage = viewModel.timeoutMessage {
                Text(timeoutMessage)
            }
        }
        .onChange(of: viewModel.errorMessage) { oldValue, newValue in
            viewModel.showErrorAlert = newValue != nil
        }
        .onChange(of: viewModel.successMessage) { oldValue, newValue in
            viewModel.handleSuccessAlert()
        }
        .onChange(of: viewModel.timeoutMessage) { oldValue, newValue in
            viewModel.handleTimeoutAlert()
        }
    }
}

#Preview {
    SignUpStep2View(viewModel: SignUpViewModel(api: MockApiManager()))
}
