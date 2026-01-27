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
        GeometryReader { geometry in
            ZStack(alignment: .top) {
                Image(.background2Ic)
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
                
                VStack(spacing: 16) {
                    UexNavigationView(title: "Add Payment Method") {
                        router.pop()
                    }
                    
                    PaddedScrollView(verticalPadding: 0, horizontalPadding: 20) {
                        VStack(spacing: 25) {
                            SelectionFieldView(
                                title: "Withdrawal type",
                                value: viewModel.selectedPaymentMethod?.label ?? "",
                                placeholder: "Select type",
                                variant: .large
                                
                            ) {
                                router.push(.withdrawalSettingsSelectType(viewModel))
                            }
                            
                            if viewModel.selectedWithdrawalType == .paypal {
                                FormFieldView(
                                    text: $viewModel.emailText,
                                    title: "Email address",
                                    placeholder: "Email",
                                    keyboardType: .emailAddress,
                                    fontSize: .headline,
                                    fieldHeight: 60,
                                    floatingLabelFontSize: .footnote,
                                    placeholderFontSize: .headline
                                )
                            } else if viewModel.selectedWithdrawalType == .zelle {
                                FormFieldView(
                                    text: $viewModel.emailText,
                                    title: "Email address",
                                    placeholder: "Email",
                                    keyboardType: .emailAddress,
                                    fontSize: .headline,
                                    fieldHeight: 60,
                                    floatingLabelFontSize: .footnote,
                                    placeholderFontSize: .headline
                                )
                                FormFieldView(
                                    text: $viewModel.phoneText,
                                    title: "Mobile Number",
                                    placeholder: "Phone",
                                    keyboardType: .phonePad,
                                    fontSize: .headline,
                                    fieldHeight: 60,
                                    floatingLabelFontSize: .footnote,
                                    placeholderFontSize: .headline
                                )
                            } else if viewModel.selectedWithdrawalType == .bank {
                                SelectionFieldView(
                                    title: "",
                                    value: viewModel.selectedCountry?.name ?? "",
                                    placeholder: "Country",
                                    fieldHeight: 60
                                ) {
                                    router.push(.withdrawalSettingsSelectCountry(viewModel))
                                }
                                .padding(.top, -10)
                                
                                FormFieldView(
                                    text: $viewModel.accountHolderText,
                                    title: "",
                                    placeholder: "Account Holders Name",
                                    fontSize: .headline,
                                    fieldHeight: 60,
                                    floatingLabelFontSize: .footnote,
                                    placeholderFontSize: .headline
                                )
                                FormFieldView(
                                    text: $viewModel.accountNumberText,
                                    title: "",
                                    placeholder: "Account Number/IBAN",
                                    fontSize: .headline,
                                    fieldHeight: 60,
                                    floatingLabelFontSize: .footnote,
                                    placeholderFontSize: .headline
                                )
                                FormFieldView(
                                    text: $viewModel.bankNameText,
                                    title: "",
                                    placeholder: "Bank Name",
                                    fontSize: .headline,
                                    fieldHeight: 60,
                                    floatingLabelFontSize: .footnote,
                                    placeholderFontSize: .headline
                                )
                                FormFieldView(
                                    text: $viewModel.swiftCodeText,
                                    title: "",
                                    placeholder: "SWIFT Code",
                                    fontSize: .headline,
                                    fieldHeight: 60,
                                    floatingLabelFontSize: .footnote,
                                    placeholderFontSize: .headline
                                )
                            }
                            
                            PrimaryActionButton(title: "Add payment method", isDisabled: viewModel.isSaving) {
                                Task {
                                    let success = await viewModel.createSetting()
                                    if success {
                                        router.pop()
                                    }
                                }
                            }
                            .padding(.top, 34)
                        }
                    }
                    .padding(.top, 16)
                }
                .frame(height: geometry.size.height, alignment: .top)
            }
            .ignoresSafeArea(.keyboard, edges: .bottom)
        }
        .navigationBarHidden(true)
    }
}

struct AddPaymentMethodView_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            AddPaymentMethodView(viewModel: paypalViewModel)
                .environmentObject(Router())
                .previewDisplayName("Add PayPal")

            AddPaymentMethodView(viewModel: zelleViewModel)
                .environmentObject(Router())
                .previewDisplayName("Add Zelle")

            AddPaymentMethodView(viewModel: bankViewModel)
                .environmentObject(Router())
                .previewDisplayName("Add Bank")
        }
    }

    private static var paypalViewModel: WithdrawalSettingsViewModel {
        let viewModel = WithdrawalSettingsViewModel(api: MockApiManager())
        viewModel.selectedWithdrawalType = .paypal
        return viewModel
    }
    
    private static var zelleViewModel: WithdrawalSettingsViewModel {
        let viewModel = WithdrawalSettingsViewModel(api: MockApiManager())
        viewModel.selectedWithdrawalType = .zelle
        return viewModel
    }
    
    private static var bankViewModel: WithdrawalSettingsViewModel {
        let viewModel = WithdrawalSettingsViewModel(api: MockApiManager())
        viewModel.selectedWithdrawalType = .bank
        viewModel.selectedCountry = CountryOption(name: "United States")
        return viewModel
    }
}

