//
//  AddPaymentMethodView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 23.01.2026.
//

import SwiftUI

struct AddPaymentMethodView: View {
    @EnvironmentObject var router: Router
    @ObservedObject var viewModel: WithdrawalSettingsViewModel
    
    var body: some View {
        ZStack {
            Image(.background2Ic)
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
            
            VStack(spacing: 16) {
                UexNavigationView(title: "Add Payment Method") {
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
                        
                        Button {
                            Task {
                                let success = await viewModel.createSetting()
                                if success {
                                    router.pop()
                                }
                            }
                        } label: {
                            Text("Add payment method")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.primary, isDisabled: viewModel.isSaving)
                        .padding(.top, 12)
                    }
                }
            }
        }
        .navigationBarHidden(true)
    }
}

struct AddPaymentMethodView_Previews: PreviewProvider {
    static var previews: some View {
        let viewModel = WithdrawalSettingsViewModel(api: MockApiManager())
        viewModel.selectedWithdrawalType = .paypal
        return AddPaymentMethodView(viewModel: viewModel)
            .environmentObject(Router())
    }
}

