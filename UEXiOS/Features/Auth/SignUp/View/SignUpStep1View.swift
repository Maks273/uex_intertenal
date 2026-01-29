//
//  SignUpStep1View.swift
//  UEXiOS
//
//  Created by Maks Paidych on 24.11.2025.
//

import SwiftUI

struct SignUpStep1View: View {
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
                    .padding(.bottom, 5)
                    
                    VStack(alignment: .leading, spacing: 25) {
                        CustomTextField(text: $viewModel.firstName, placeholder: "First Name", isMandatory: true, showError: $viewModel.showFirstNameError)
                        
                        CustomTextField(text: $viewModel.lastName, placeholder: "Last Name", isMandatory: true, showError: $viewModel.showLastNameError)
                        
                        CustomTextField(
                            text: $viewModel.email,
                            placeholder: "Email",
                            isMandatory: true,
                            showError: $viewModel.showEmailError,
                            isEmailField: true,
                            showFormatError: $viewModel.showEmailFormatError
                        )
                        
                        CustomTextField(text: $viewModel.phoneNumber, placeholder: "Phone", isMandatory: false, keyboardType: .numberPad)
                    }
                    .padding(.bottom, 20)
                    
                    AsyncButton {
                        if viewModel.validateStep1() {
                            router.push(.signUpStep2(viewModel))
                        }
                    } label: {
                        HStack(spacing: 12) {
                            if viewModel.loadingState == .loading {
                                TwoCircleSpinner()
                            }
                            
                            Text("Next")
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
    }
}

#Preview {
    SignUpStep1View(viewModel: SignUpViewModel(api: MockApiManager()))
}
