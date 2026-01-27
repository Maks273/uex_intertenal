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
        GeometryReader { geometry in
            ZStack(alignment: .top) {
                Image(.background2Ic)
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
                
                VStack(spacing: 16) {
                    UexNavigationView(title: "Edit Payment Method") {
                        router.pop()
                    }
                    
                    PaddedScrollView(verticalPadding: 0, horizontalPadding: 20) {
                        VStack(spacing: 25) {
                            SelectionFieldView(
                                title: "Withdrawal type",
                            value: viewModel.selectedPaymentMethod?.label ?? viewModel.selectedMethod?.label ?? viewModel.selectedWithdrawalType?.rawValue ?? "",
                                placeholder: "Select type",
                                variant: .large,
                                showsIcon: false,
                                isInteractive: false,
                            )
                            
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
                                .padding(.top, -20)
                                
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
                            
                            HStack(spacing: 12) {
                                SecondaryActionButton(title: "Delete") {
                                    viewModel.showDeleteConfirm = true
                                }
                                .frame(maxWidth: .infinity)
                                .frame(height: 44)
                                
                                PrimaryActionButton(title: "Save", isDisabled: viewModel.isSaving) {
                                    Task {
                                        let success = await viewModel.updateSetting()
                                        if success {
                                            router.pop()
                                        }
                                    }
                                }
                                .frame(maxWidth: .infinity)
                                .frame(height: 44)
                                
                            }
                            .padding(.top, 50)
                        }
                    }
                    .padding(.top, 16)
                }
                .frame(height: geometry.size.height, alignment: .top)
                
                if viewModel.showDeleteConfirm {
                    deleteConfirmation
                }
            }
            .ignoresSafeArea(.keyboard, edges: .bottom)
        }
        .navigationBarHidden(true)
    }
    
    private var deleteConfirmation: some View {
        ZStack {
            VisualEffectView(effect: UIBlurEffect(style: .systemUltraThinMaterial))
                .ignoresSafeArea()
                .overlay(Color.black.opacity(0.35))
                .onTapGesture { viewModel.showDeleteConfirm = false }
            
            VStack {
                Spacer()
                
                VStack(spacing: 20) {
                    Text("Delete payment method?")
                        .customFont(font: .robotoBold, size: .title2)
                        .foregroundStyle(.primaryText)
                    
                    Text("Are you sure you want to delete this payment method?\nYou won’t be able to use it for future payments.")
                        .customFont(font: .robotoRegular, size: .body)
                        .foregroundStyle(.primaryText)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 6)
                    
                    HStack(spacing: 12) {
                        SecondaryActionButton(title: "Cancel") {
                            viewModel.showDeleteConfirm = false
                        }
                        .frame(height: 44)
                        
                        PrimaryActionButton(title: "Delete", isDisabled: viewModel.isSaving) {
                            Task {
                                let success = await viewModel.deleteSetting()
                                viewModel.showDeleteConfirm = false
                                if success {
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                        var path = NavigationPath()
                                        path.append(AppRoute.withdrawalSettings(viewModel))
                                        router.globalPath = path
                                    }
                                }
                            }
                        }
                        .frame(height: 44)
                    }
                    .padding(.top, 30)
                    .padding(.bottom, 70)
                }
                .padding(.horizontal, 20)
                .padding(.top, 30)
                .padding(.bottom, 24)
                .frame(maxWidth: .infinity)
                .background(Color.primaryBackground)
                .clipShape(RoundedCorner(radius: 25, corners: [.topLeft, .topRight]))
                .padding(.bottom, 8)
            }
        }
    }
}

struct EditPaymentMethodView_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            EditPaymentMethodView(viewModel: paypalViewModel)
                .environmentObject(Router())
                .previewDisplayName("Edit PayPal")
            
            EditPaymentMethodView(viewModel: zelleViewModel)
                .environmentObject(Router())
                .previewDisplayName("Edit Zelle")
            
            EditPaymentMethodView(viewModel: bankViewModel)
                .environmentObject(Router())
                .previewDisplayName("Edit Bank")
        }
    }

    private static var paypalViewModel: WithdrawalSettingsViewModel {
        let viewModel = WithdrawalSettingsViewModel(api: MockApiManager())
        viewModel.selectedWithdrawalType = .paypal
        viewModel.emailText = "alexsandr.jonson@example.com"
        return viewModel
    }
    
    private static var zelleViewModel: WithdrawalSettingsViewModel {
        let viewModel = WithdrawalSettingsViewModel(api: MockApiManager())
        viewModel.selectedWithdrawalType = .zelle
        viewModel.emailText = "alexsandr.jonson@example.com"
        viewModel.phoneText = "+12015550123"
        return viewModel
    }
    
    private static var bankViewModel: WithdrawalSettingsViewModel {
        let viewModel = WithdrawalSettingsViewModel(api: MockApiManager())
        viewModel.selectedWithdrawalType = .bank
        viewModel.selectedCountry = CountryOption(name: "United States")
        viewModel.accountHolderText = "Alex Jonson"
        viewModel.accountNumberText = "1234 5678 9123 1234"
        viewModel.bankNameText = "Bank of America"
        viewModel.swiftCodeText = "1234"
        return viewModel
    }
}

