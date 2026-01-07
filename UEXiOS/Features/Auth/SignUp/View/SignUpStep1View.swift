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
    @State private var showFirstNameError = false
    @State private var showLastNameError = false
    @State private var showEmailError = false
    @State private var showEmailFormatError = false
    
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
                        CustomTextField(text: $viewModel.firstName, placeholder: "First Name", isMandatory: true, showError: $showFirstNameError)
                        
                        CustomTextField(text: $viewModel.lastName, placeholder: "Last Name", isMandatory: true, showError: $showLastNameError)
                        
                        CustomTextField(text: $viewModel.email, placeholder: "Email", isMandatory: true, showError: $showEmailError, isEmailField: true, showFormatError: $showEmailFormatError)
                        
                        CustomTextField(text: $viewModel.phoneNumber, placeholder: "Phone", isMandatory: false)
                    }
                    .padding(.bottom, 20)
                    
                    Button {
                        var hasError = false
                        
                        if viewModel.firstName.isEmpty {
                            showFirstNameError = true
                            hasError = true
                        }
                        
                        if viewModel.lastName.isEmpty {
                            showLastNameError = true
                            hasError = true
                        }
                        
                        if viewModel.email.isEmpty {
                            showEmailError = true
                            hasError = true
                        } else if !viewModel.email.isValidEmail() {
                            showEmailFormatError = true
                            hasError = true
                        }
                        
                        if !hasError {
                            router.push(.signUpStep2(viewModel))
                        }
                    } label: {
                        Text("Next")
                            .buttonStyle(.primary)
                    }
                }
            }
        }
        .gradientBackground()
        .focusCancellable()
    }
}

#Preview {
    SignUpStep1View(viewModel: SignUpViewModel(api: MockApiManager()))
}
