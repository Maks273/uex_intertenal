//
//  LoginView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 24.11.2025.
//

import SwiftUI

struct LoginView: View {
    @StateObject private var viewModel: LoginViewModel
    private var openedFromEmailConfirmation: Bool
    
    init(viewModel: LoginViewModel, openedFromEmailConfirmation: Bool = true) {
        _viewModel = StateObject(wrappedValue: viewModel)
        self.openedFromEmailConfirmation = openedFromEmailConfirmation
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 30) {
            Button {
                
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
                        
                        CustomTextField(text: $viewModel.password, placeholder: "Password", isMandatory: true)
                    }
                    
                    HStack {
                        Spacer()
                        
                        Button {
                            
                        } label: {
                            Text("Forgot password?")
                                .buttonStyle(.secondary(fontSize: .body))
                                .underline()
                        }
                    }
                    .padding(.top, -5)
                    
                    Button {
                        
                    } label: {
                        Text("Login")
                            .buttonStyle(.primary)
                    }
                }
            }
        }
        .background(Image(.backgraundIc))
    }
}

#Preview {
    LoginView(viewModel: LoginViewModel())
}
