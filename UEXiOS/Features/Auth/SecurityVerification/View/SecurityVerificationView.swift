//
//  SecurityVerificationView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 24.11.2025.
//

import SwiftUI
import UIKit

struct SecurityVerificationView: View {
    @EnvironmentObject private var router: Router
    @EnvironmentObject private var windowManager: WindowManager
    @Environment(\.hasKeyboardDoneToolbarHost) private var hasKeyboardDoneToolbarHost
    @StateObject private var viewModel: SecurityVerificationViewModel
    @FocusState private var focusedField: Int?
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
                                TextField("", text: $viewModel.codes[index])
                                    .keyboardType(.numberPad)
                                    .multilineTextAlignment(.center)
                                    .font(.custom("Roboto-Bold", size: 16))
                                    .foregroundColor(.primaryText)
                                    .frame(width: max(0, CGFloat(geometry.size.width / 6) - 19), height: max(0, CGFloat(geometry.size.width / 6) - 19))
                                    .background(Color.white.opacity(0.05))
                                    .cornerRadius(12)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(focusedField == index ? Color.primaryGreen : Color.white.opacity(0.1), lineWidth: 1)
                                    )
                                    .focused($focusedField, equals: index)
                                    .onChange(of: viewModel.codes[index]) { oldValue, newValue in
                                        if newValue.count > 1 {
                                            viewModel.codes[index] = String(newValue.prefix(1))
                                        }
                                        
                                        if !newValue.isEmpty && index < 5 {
                                            focusedField = index + 1
                                        }
                                        
                                        if newValue.isEmpty && index > 0 {
                                            focusedField = index - 1
                                        }
                                        
                                        if viewModel.code.count == 6 {
                                            Task {
                                                await viewModel.verifyCode()
                                            }
                                        }
                                    }
                            }
                        }
                        
                        AsyncButton {
                            _ = await viewModel.verifyCode()
                        } label: {
                            HStack(spacing: 12) {
                                if viewModel.loadingState == .loading {
                                    PrimaryButtonSpinner()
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
            .toolbar {
                if !hasKeyboardDoneToolbarHost {
                    ToolbarItemGroup(placement: .keyboard) {
                        Spacer()
                        Button("Done") {
                            focusedField = nil
                            hideKeyboard()
                        }
                    }
                }
            }
        }
        .onChange(of: viewModel.shouldNavigateToSignIn) { _, newValue in
            if newValue {
                router.popToRoot()
                router.push(.login(LoginViewModel(api: viewModel.api), false))
            }
        }
        .onChange(of: viewModel.shouldNavigateToDashboard) { _, newValue in
            if newValue {
                router.popToRoot()
                windowManager.currentWindow = .loading
            }
        }
        .toastable()
    }
}

#Preview {
    SecurityVerificationView(viewModel: SecurityVerificationViewModel(api: MockApiManager(), pendingToken: "token"))
}
