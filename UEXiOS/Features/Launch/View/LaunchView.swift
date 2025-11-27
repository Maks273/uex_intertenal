//
//  LaunchView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 24.11.2025.
//

import SwiftUI

struct LaunchView: View {
    @EnvironmentObject private var router: Router
    
    private let api: APIManagerProtocol
    
    init(api: APIManagerProtocol) {
        self.api = api
    }
    
    var body: some View {
        PaddedScrollView(isFixedHeight: true) {
            VStack(alignment: .center, spacing: 0) {
                Spacer()
                
                Image(.launchIc)
                
                Text("WELCOME TO UEX US")
                    .frame(maxWidth: .infinity)
                    .customFont(font: .robotoBold, size: .largeTitle)
                    .foregroundStyle(.primaryText)
                    .kerning(1.4)
                    .padding(.bottom, 15)
                
                Text("Your regulated platform for trading, security, and smart financial tools.")
                    .customFont(font: .robotoRegular, size: .headline)
                    .foregroundStyle(.secondaryText)
                    .multilineTextAlignment(.center)
                    .padding(.bottom, 45)
                
                Button {
                    router.push(.signUpStep1(SignUpViewModel(api: api)))
                } label: {
                    Text("Sign Up")
                        .buttonStyle(.primary)
                }
                .padding(.bottom, 15)
                
                HStack(alignment: .center, spacing: 8) {
                    Spacer()
                    
                    Text("Already have an account?")
                        .customFont()
                        .foregroundStyle(.primaryText)
                    
                    Button {
                        router.push(.login(LoginViewModel(api: api), false))
                    } label: {
                        HStack(alignment: .center, spacing: 10) {
                            
                            
                            Text("Log in")
                                .buttonStyle(.secondary(fontSize: .body))
                        }
                    }
                    
                    Spacer()
                }
                
                Spacer()
            }
        }
        .gradientBackground()
    }
}

#Preview {
    LaunchView(api: MockApiManager())
}
