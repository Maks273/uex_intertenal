//
//  WithdrawCashConfirmView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 23.01.2026.
//

import SwiftUI

struct WithdrawCashConfirmView: View {
    @EnvironmentObject var router: Router
    @ObservedObject var viewModel: WithdrawCashViewModel
    
    var body: some View {
        ZStack {
            Image(.background2Ic)
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
            
            VStack(spacing: DesignSystem.Spacing.l) {
                UexNavigationView(title: "Confirm Your Withdraw") {
                    router.pop()
                }
                
                PaddedScrollView(verticalPadding: 0, horizontalPadding: DesignSystem.Spacing.xxl) {
                    VStack(spacing: 18) {
                    if let method = viewModel.selectedPaymentMethod {
                        PaymentMethodCardView(method: method.displayMethod, imageURL: method.logoUrl)
                        }
                        
                        KeyValueListView {
                            KeyValueRowView(title: "Payment Method", value: viewModel.selectedPaymentMethod?.label ?? "-")
                            
                            if let phone = viewModel.selectedPaymentMethod?.phone, !phone.isEmpty {
                                KeyValueRowView(title: "Mobile Number", value: phone)
                            }
                            
                            if let email = viewModel.selectedPaymentMethod?.email, !email.isEmpty {
                                KeyValueRowView(title: "Email", value: email)
                            }
                            
                            if (viewModel.selectedPaymentMethod?.phone?.isEmpty ?? true)
                                && (viewModel.selectedPaymentMethod?.email?.isEmpty ?? true) {
                                KeyValueRowView(title: "Mobile Number", value: "-")
                            }
                            
                            KeyValueRowView(title: "Withdraw Amount", value: viewModel.withdrawAmountText)
                            KeyValueRowView(title: "Fee", value: viewModel.feeText, showsDivider: false)
                            KeyValueRowView(
                                title: "Total",
                                value: viewModel.totalText,
                                titleColor: .primaryLightBlue,
                                valueColor: .primaryLightBlue,
                                showsDivider: false,
                                isHighlighted: true
                            )
                            .padding(.vertical, 5)
                            .padding(.horizontal, -12)
                        }
                        
                        Button {
                            Task {
                                let success = await viewModel.submitWithdrawal()
                                if success {
                                    router.push(.withdrawCashComplete(viewModel))
                                }
                            }
                        } label: {
                            Text("Confirm & Withdraw")
                                .padding(.vertical, 4)
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.primary, isDisabled: viewModel.isSubmitting)
                        .padding(.top, 12)
                    }
                }
            }
            .padding(.top)
        }
        .navigationBarHidden(true)
    }
}

struct WithdrawCashConfirmView_Previews: PreviewProvider {
    static var previews: some View {
        let viewModel = WithdrawCashViewModel(api: MockApiManager())
        viewModel.selectedPaymentMethod = WithdrawalSettingItem(
            id: 5,
            paymentMethodId: 7,
            label: "Zelle",
            img: "/assets/images/payment-method/zelle.png",
            email: nil,
            phone: "+380 956 567 880"
        )
        viewModel.selectedCurrency = CurrencyDetail(
            id: 1,
            name: "US Dollar",
            code: "USD",
            symbol: "$",
            decimal: 2,
            logo: "icons8-us-dollar-64.png",
            type: "fiat",
            isBase: true,
            network: "",
            chain: nil
        )
        return WithdrawCashConfirmView(viewModel: viewModel)
            .environmentObject(Router())
    }
}

