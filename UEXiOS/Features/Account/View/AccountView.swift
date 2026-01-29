//
//  AccountView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 29.01.2026.
//

import SwiftUI

struct AccountView: View {
    @ObservedObject private var viewModel: LoggedInViewModel
    
    init(viewModel: LoggedInViewModel) {
        self.viewModel = viewModel
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 30) {
            Text("ACCOUNT")
                .customFont(font: .robotoBold, size: .titleXL)
                .foregroundStyle(.primaryText)
                .kerning(1.25)
                .padding(.horizontal, 25)
            
            AsyncButton {
                await viewModel.logout()
            } label: {
                HStack(spacing: 12) {
                    if viewModel.isLoggingOut {
                        TwoCircleSpinner()
                    }
                    
                    Text("Logout")
                }
                .buttonStyle(.primary, isDisabled: viewModel.isLoggingOut)
                .padding(.horizontal, 25)
            }
            .disabled(viewModel.isLoggingOut)
            
            Spacer()
        }
        .padding(.top, 25)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
}

#Preview {
    AccountView(viewModel: LoggedInViewModel(api: MockApiManager(), windowManager: WindowManager()))
}
