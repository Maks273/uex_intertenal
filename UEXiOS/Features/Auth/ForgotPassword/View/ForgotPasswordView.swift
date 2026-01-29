//
//  ForgotPasswordView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 24.11.2025.
//

import SwiftUI

struct ForgotPasswordView: View {
    @EnvironmentObject private var router: Router
    @StateObject private var viewModel: ForgotPasswordViewModel
    @State private var showEmailError = false
    @State private var showEmailFormatError = false
    
    init(viewModel: ForgotPasswordViewModel) {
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
                    VStack(alignment: .leading, spacing: 15) {
                        Text("PASSWORD RECOVERY")
                            .customFont(font: .robotoBold, size: .titleXL)
                            .foregroundStyle(.primaryText)
                            .kerning(1.25)
                        
                        Text("It looks like you’ve forgotten your password. No worries – we’re here to help!")
                        .customFont(font: .robotoRegular, size: .headline)
                        .foregroundStyle(.primaryText)
                    }
                    
                    (
                        Text("Please enter your email address\n") +
                        Text("your*****@example.com").foregroundColor(.secondaryButtonText) +
                        Text(" below, and we’ll send you a link to reset your password")
                    )
                    .customFont()
                    .foregroundStyle(.primaryText)
                    
                    CustomTextField(text: $viewModel.email, placeholder: "Email", isMandatory: true, showError: $showEmailError, isEmailField: true, showFormatError: $showEmailFormatError)
                        .padding(.top, -10)
                        .padding(.bottom, 20)
                    
                    AsyncButton {
                        if viewModel.email.isEmpty {
                            showEmailError = true
                        } else if !viewModel.email.isValidEmail() {
                            showEmailFormatError = true
                        } else {
                            let isSent = await viewModel.sendResetEmail()
                            if isSent {
                                router.push(.forgotPasswordEmailSent(viewModel))
                            }
                        }
                    } label: {
                        HStack(spacing: 12) {
                            if viewModel.loadingState == .loading {
                                TwoCircleSpinner()
                            }
                            
                            Text("Send")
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
    ForgotPasswordView(viewModel: ForgotPasswordViewModel(api: MockApiManager()))
}
