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
                    .padding(.horizontal, 23)
                    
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
                            
                            if viewModel.isLoading {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle())
                                    .scaleEffect(1.5)
                                    .padding()
                            } else {
                                formFields
                            }
                            
                            PrimaryActionButton(
                                title: "Add payment method",
                                isDisabled: viewModel.isSaving || !viewModel.isFormValid
                            ) {
                                Task {
                                    let success = await viewModel.createSetting()
                                    if success {
                                        router.pop()
                                    }
                                }
                            }
                            .padding(.top, 34)
                            .padding(.bottom, viewModel.selectedWithdrawalType == .bank ? 40 : 0)
                        }
                    }
                    .padding(.top, 16)
                }
                .frame(height: geometry.size.height, alignment: .top)
            }
            .ignoresSafeArea(.keyboard, edges: .bottom)
            .onAppear {
                if viewModel.availablePaymentMethods.isEmpty {
                    Task {
                        await viewModel.loadPaymentMethods()
                    }
                }
            }
        }
        .navigationBarHidden(true)
        .toastable()
    }
    
    private var formFields: some View {
        VStack(spacing: 25) {
            if viewModel.selectedWithdrawalType == .paypal {
                FormFieldView(
                    text: $viewModel.emailText,
                    title: "Email address",
                    placeholder: "Email",
                    keyboardType: .emailAddress,
                    fontSize: .headline,
                    fieldHeight: 60,
                    floatingLabelFontSize: .footnote,
                    placeholderFontSize: .headline,
                    isMandatory: true
                )
            } else if viewModel.selectedWithdrawalType == .zelle {
                FormFieldView(
                    text: $viewModel.zelleIdText,
                    title: "Zelle Id (Email or Phone number)",
                    placeholder: "Email or Phone number",
                    keyboardType: .default,
                    fontSize: .headline,
                    fieldHeight: 60,
                    floatingLabelFontSize: .footnote,
                    placeholderFontSize: .headline,
                    isMandatory: true
                )
            } else if viewModel.selectedWithdrawalType == .wise {
                FormFieldView(
                    text: $viewModel.wiseTagText,
                    title: "Wise Tag",
                    placeholder: "Wise Tag",
                    keyboardType: .default,
                    fontSize: .headline,
                    fieldHeight: 60,
                    floatingLabelFontSize: .footnote,
                    placeholderFontSize: .headline,
                    isMandatory: true
                )
            } else if viewModel.selectedWithdrawalType == .bank || viewModel.selectedWithdrawalType == .wire {
                VStack(spacing: 25) {
                    SelectionFieldView(
                        title: "",
                        value: viewModel.selectedCountry?.name ?? "",
                        placeholder: "Country",
                        fieldHeight: 60
                    ) {
                        router.push(.withdrawalSettingsSelectCountry(viewModel))
                    }
                    
                    FormFieldView(
                        text: $viewModel.accountNameText,
                        title: "",
                        placeholder: "Account Holders Name",
                        fontSize: .headline,
                        fieldHeight: 60,
                        floatingLabelFontSize: .footnote,
                        placeholderFontSize: .headline,
                        isMandatory: true
                    )
                    FormFieldView(
                        text: $viewModel.accountNumberText,
                        title: "",
                        placeholder: "Account Number/IBAN",
                        fontSize: .headline,
                        fieldHeight: 60,
                        floatingLabelFontSize: .footnote,
                        placeholderFontSize: .headline,
                        isMandatory: true
                    )
                    FormFieldView(
                        text: $viewModel.bankNameText,
                        title: "",
                        placeholder: "Bank Name",
                        fontSize: .headline,
                        fieldHeight: 60,
                        floatingLabelFontSize: .footnote,
                        placeholderFontSize: .headline,
                        isMandatory: true
                    )
                    FormFieldView(
                        text: $viewModel.branchNameText,
                        title: "",
                        placeholder: "Branch Name",
                        fontSize: .headline,
                        fieldHeight: 60,
                        floatingLabelFontSize: .footnote,
                        placeholderFontSize: .headline,
                        isMandatory: true
                    )
                    FormFieldView(
                        text: $viewModel.branchCityText,
                        title: "",
                        placeholder: "Branch City",
                        fontSize: .headline,
                        fieldHeight: 60,
                        floatingLabelFontSize: .footnote,
                        placeholderFontSize: .headline,
                        isMandatory: true
                    )
                    FormFieldView(
                        text: $viewModel.billingAddressText,
                        title: "",
                        placeholder: "Billing Address",
                        fontSize: .headline,
                        fieldHeight: 60,
                        floatingLabelFontSize: .footnote,
                        placeholderFontSize: .headline,
                        isMandatory: true
                    )
                    FormFieldView(
                        text: $viewModel.swiftCodeText,
                        title: "",
                        placeholder: "SWIFT Code",
                        fontSize: .headline,
                        fieldHeight: 60,
                        floatingLabelFontSize: .footnote,
                        placeholderFontSize: .headline,
                        isMandatory: true
                    )
                }
            }
        }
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

