//
//  ConfirmEmailView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 24.11.2025.
//

import SwiftUI

struct ConfirmEmailView: View {
    @EnvironmentObject private var router: Router
    @StateObject private var viewModel: ConfirmEmailViewModel
    
    init(viewModel: ConfirmEmailViewModel) {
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
                VStack(alignment: .leading, spacing: 20) {
                    Text("PLEASE CONFIRM YOUR EMAIL ADDRESS")
                        .customFont(font: .robotoBold, size: .titleXL)
                        .foregroundStyle(.primaryText)
                        .kerning(1.25)
                        .padding(.bottom, 10)
                    
                    HStack {
                        Spacer()
                        
                        Image(.envelopeIc)
                        
                        Spacer()
                    }
                    
                    Text("We’ve sent a confirmation email to youremail@example.com To complete your registration, please check your inbox and click the link in the email to verify your email address.")
                        .customFont()
                        .foregroundStyle(.primaryText)
                    
                    Text("If you don’t see the email, please check your spam or junk folder")
                        .frame(maxWidth: .infinity, alignment: .center)
                        .customFont(font: .robotoRegular, size: .footnote)
                        .foregroundStyle(.primaryText)
                        .multilineTextAlignment(.center)
                        .padding(10)
                        .background(.white.opacity(0.1))
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                        .shadow(color: Color(red: 0, green: 0.04, blue: 0.15).opacity(0.7), radius: 15, x: 8, y: 8)
                    
                    VStack(alignment: .center, spacing: 10) {
                        Text("Didn't receive the email?")
                            .customFont(font: .robotoMedium, size: .footnote)
                            .foregroundStyle(.tertiaryText)
                        
                        Button {
                            
                        } label: {
                            Text("Resend Confirmation Email")
                                .customFont(font: .robotoBold, size: .body)
                                .buttonStyle(.primary)
                        }
                        .padding(.horizontal, 25)
                    }
                    .padding(10)
                    .background(.white.opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                    .shadow(color: Color(red: 0, green: 0.04, blue: 0.15).opacity(0.7), radius: 15, x: 8, y: 8)
                }
            }
        }
        .gradientBackground()
    }
}

#Preview {
    ConfirmEmailView(viewModel: ConfirmEmailViewModel(email: "max@uex.com"))
}
