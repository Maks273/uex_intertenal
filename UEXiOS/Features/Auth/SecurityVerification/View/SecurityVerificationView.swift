//
//  SecurityVerificationView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 24.11.2025.
//

import SwiftUI

struct SecurityVerificationView: View {
    @EnvironmentObject private var router: Router
    @EnvironmentObject private var windowManager: WindowManager
    @StateObject private var viewModel: SecurityVerificationViewModel
    private let boxAmount: Int = 6
    
    init(viewModel: SecurityVerificationViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }
    
    var body: some View {
        GeometryReader { geometry in
            VStack(alignment: .leading, spacing: 30) {
                Button {
                    viewModel.cancelVerification()
                } label: {
                    Image(.backIc)
                        .padding(.leading, 23)
                }
                
                PaddedScrollView(verticalPadding: 0) {
                    VStack(alignment: .leading, spacing: 30) {
                        Text("SECURITY VERIFICATION")
                            .customFont(font: .robotoBold, size: .titleXL)
                            .foregroundStyle(.primaryText)
                            .kerning(1.25)
                        
                        VStack(alignment: .leading, spacing: 5) {
                            Text("Use the code from the")
                            
                            HStack(alignment: .center, spacing: 8) {
                                Image(.googleAuthIc)
                                
                                Text("Google Authenticator app:")
                            }
                            
                        }
                        .customFont(font: .robotoBold, size: .body)
                        .foregroundStyle(.primaryText)
                        
                        HStack(spacing: 12) {
                            ForEach(0..<6, id: \.self) { index in
                                VerficationTextField(text: $viewModel.codes[index], isFirstResponder: viewModel.isFirstResponders[index],
                                                     onChanged: { value in
                                    viewModel.changeFirstResponder(index + 1)
                                },
                                                     onDelete: {
                                    viewModel.changeFirstResponder(index - 1)
                                })
                                .frame(width: max(0, CGFloat(geometry.size.width / 6) - 19), height: max(0, CGFloat(geometry.size.width / 6) - 19))
                            }
                        }
                        
                        /*
                        HStack(alignment: .center, spacing: 15) {
                            Button {
                                viewModel.rememberDevice.toggle()
                            } label: {
                                Image(viewModel.rememberDevice ? .checkboxSelectedIc : .checkBoxIc)
                            }
                            .buttonStyle(.plain)
                            
                            Text("Remember me in this device for 1 week")
                                .customFont(font: .robotoRegular, size: .footnote)
                                .foregroundStyle(.primaryText)
                        }
                         */
                        
                        AsyncButton {
                            _ = await viewModel.verifyCode()
                        } label: {
                            HStack(spacing: 12) {
                                if viewModel.loadingState == .loading {
                                    TwoCircleSpinner()
                                }
                                
                                Text("Continue")
                            }
                            .buttonStyle(.primary, isDisabled: viewModel.code.count != boxAmount)
                        }
                        .disabled(viewModel.code.count != boxAmount)
                    }
                }
            }
            .gradientBackground()
        }
        .onChange(of: viewModel.shouldNavigateToSignIn) { _, newValue in
            if newValue {
                router.popToRoot()
                router.push(.login(LoginViewModel(api: viewModel.api), false))
            }
        }
        .onChange(of: viewModel.shouldNavigateToDashboard) { _, newValue in
            if newValue {
                router.push(.loggedIn(LoggedInViewModel(api: viewModel.api, windowManager: windowManager)))
            }
        }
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
    SecurityVerificationView(viewModel: SecurityVerificationViewModel(api: MockApiManager(), pendingToken: "token"))
}
