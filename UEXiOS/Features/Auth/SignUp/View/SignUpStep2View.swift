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
                        CustomTextField(text: $viewModel.password, placeholder: "Password", isMandatory: false, secureField: true)
                        
                        CustomTextField(text: $viewModel.confirmPassword, placeholder: "Confirm password", isMandatory: false, secureField: true)
                    }
                    .padding(.bottom, 20)
                    
                    HStack(alignment: .center, spacing: 15) {
                        Image(.checkBoxIc)
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text("I have read and accepted the terms of the UEXAPP")
                                .customFont(font: .robotoRegular, size: .footnote)
                                .foregroundStyle(.primaryText)
                            
                            Button {
                                
                            } label: {
                                Text("Privacy Policy")
                            }
                            .buttonStyle(.secondary(fontSize: .footnote))
                        }
                    }
                    
                    Button {
                        
                    } label: {
                        Text("Continue")
                            .buttonStyle(.primary)
                    }
                }
            }
        }
        .gradientBackground()
    }
}

#Preview {
    SignUpStep2View(viewModel: SignUpViewModel(api: MockApiManager()))
}
