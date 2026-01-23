//
//  EditPaymentMethodView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 23.01.2026.
//

import SwiftUI

struct EditPaymentMethodView: View {
    @EnvironmentObject var router: Router
    @ObservedObject var viewModel: WithdrawalSettingsViewModel
    
    var body: some View {
        ZStack {
            Image(.background2Ic)
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
            
            VStack(spacing: 16) {
                UexNavigationView(title: "Edit Payment Method") {
                    router.pop()
                }
                
                PaddedScrollView(verticalPadding: 0, horizontalPadding: 20) {
                    VStack(spacing: 16) {
                        SelectionFieldView(
                            title: "Withdrawal type",
                            value: viewModel.selectedWithdrawalType?.rawValue ?? "",
                            placeholder: "Select type"
                        ) {
                            router.push(.withdrawalSettingsSelectType(viewModel))
                        }
                        
                        if viewModel.selectedWithdrawalType == .paypal {
                            FormFieldView(text: $viewModel.emailText, placeholder: "Email address", keyboardType: .emailAddress)
                        } else if viewModel.selectedWithdrawalType == .zelle {
                            FormFieldView(text: $viewModel.emailText, placeholder: "Email address", keyboardType: .emailAddress)
                            FormFieldView(text: $viewModel.phoneText, placeholder: "Mobile Number", keyboardType: .phonePad)
                        } else if viewModel.selectedWithdrawalType == .bank {
                            SelectionFieldView(
                                title: "Country",
                                value: viewModel.selectedCountry?.name ?? "",
                                placeholder: "Country"
                            ) {
                                router.push(.withdrawalSettingsSelectCountry(viewModel))
                            }
                            
                            FormFieldView(text: $viewModel.accountHolderText, placeholder: "Account Holders Name")
                            FormFieldView(text: $viewModel.accountNumberText, placeholder: "Account Number/IBAN")
                            FormFieldView(text: $viewModel.bankNameText, placeholder: "Bank Name")
                            FormFieldView(text: $viewModel.swiftCodeText, placeholder: "SWIFT Code")
                        }
                        
                        HStack(spacing: 12) {
                            Button {
                                viewModel.showDeleteConfirm = true
                            } label: {
                                Text("Delete")
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.secondary(fontSize: .body))
                            
                            Button {
                                Task {
                                    let success = await viewModel.updateSetting()
                                    if success {
                                        router.pop()
                                    }
                                }
                            } label: {
                                Text("Save")
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.primary, isDisabled: viewModel.isSaving)
                        }
                        .padding(.top, 8)
                    }
                }
            }
            
            if viewModel.showDeleteConfirm {
                deleteConfirmation
            }
        }
        .navigationBarHidden(true)
    }
    
    private var deleteConfirmation: some View {
        ZStack {
            Color.black.opacity(0.5)
                .ignoresSafeArea()
                .onTapGesture { viewModel.showDeleteConfirm = false }
            
            VStack(spacing: 16) {
                Text("Delete payment method?")
                    .customFont(font: .robotoBold, size: .headline)
                    .foregroundStyle(.primaryText)
                
                Text("Are you sure you want to delete this payment method?\nYou won’t be able to use it for future payments.")
                    .customFont(font: .robotoRegular, size: .body)
                    .foregroundStyle(.secondaryText)
                    .multilineTextAlignment(.center)
                
                HStack(spacing: 12) {
                    Button("Cancel") {
                        viewModel.showDeleteConfirm = false
                    }
                    .buttonStyle(.secondary(fontSize: .body))
                    
                    Button("Delete") {
                        Task {
                            let success = await viewModel.deleteSetting()
                            viewModel.showDeleteConfirm = false
                            if success {
                                router.pop()
                            }
                        }
                    }
                    .buttonStyle(.primary, isDisabled: viewModel.isSaving)
                }
            }
            .padding(20)
            .background(Color.primaryBackground)
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .padding(.horizontal, 30)
        }
    }
}

struct EditPaymentMethodView_Previews: PreviewProvider {
    static var previews: some View {
        let viewModel = WithdrawalSettingsViewModel(api: MockApiManager())
        viewModel.selectedWithdrawalType = .bank
        return EditPaymentMethodView(viewModel: viewModel)
            .environmentObject(Router())
    }
}

