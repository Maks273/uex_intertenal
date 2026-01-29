//
//  ForgotPasswordEmailSentView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 24.11.2025.
//

import SwiftUI

struct ForgotPasswordEmailSentView: View {
    @EnvironmentObject private var router: Router
    @StateObject private var viewModel: ForgotPasswordViewModel
    
    init(viewModel: ForgotPasswordViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 30) {
            Button {
                router.popToRoot()
                router.push(.login(LoginViewModel(api: viewModel.api), false))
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
                    
                    HStack(alignment: .center, spacing: 20) {
                        Image(.envelopeIc)
                            .renderingMode(.template)
                            .tint(Color(hex: "#081327"))
                        
                        VStack(alignment: .leading, spacing: 0) {
                            Text("CHECK YOUR INBOX")
                                .foregroundStyle(.primaryGreen)
                            
                            Text("for the password reset email")
                                .foregroundStyle(.primaryText)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .customFont(font: .robotoBold, size: .headline)
                    }
                    .padding(.vertical, 15)
                    .padding(.horizontal, 20)
                    .background(.white.opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                    .shadow(color: Color(red: 0, green: 0.04, blue: 0.15).opacity(0.7), radius: 15, x: 8, y: 8)
                    
                    Text("Simply click the link in the email to create a new password")
                        .frame(maxWidth: .infinity)
                        .multilineTextAlignment(.center)
                        .customFont()
                        .foregroundStyle(.primaryText)
                }
            }
        }
        .gradientBackground()
    }
}

#Preview {
    ForgotPasswordEmailSentView(viewModel: ForgotPasswordViewModel(api: MockApiManager()))
}
