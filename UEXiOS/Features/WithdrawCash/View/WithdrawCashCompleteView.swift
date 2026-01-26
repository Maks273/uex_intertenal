//
//  WithdrawCashCompleteView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 23.01.2026.
//

import SwiftUI

struct WithdrawCashCompleteView: View {
    @EnvironmentObject var router: Router
    @ObservedObject var viewModel: WithdrawCashViewModel
    
    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .top) {
                Image(.background2Ic)
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
                
                VStack(spacing: 16) {
                    UexNavigationView(title: "Withdraw complete") {
                        router.popToRoot()
                    }
                    
                    PaddedScrollView(verticalPadding: 0, horizontalPadding: 20) {
                        SuccessCompleteView(
                            title: "SUCCESS!",
                            message: "Money has been successfully withdrawed",
                            primaryInfo: {
                                HStack(spacing: 8) {
                                    Text("Withdrawed Amount")
                                        .customFont(font: .robotoBold, size: .body)
                                        .foregroundStyle(.primaryGreen)
                                    
                                    Spacer()
                                    
                                    Text(viewModel.totalText)
                                        .customFont(font: .robotoBold, size: .body)
                                        .foregroundStyle(.primaryGreen)
                                }
                                .padding(.vertical, 15)
                                .padding(.horizontal, 14)
                                .frame(maxWidth: .infinity)
                                .background(Color.primaryGreen.opacity(0.1))
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                            },
                            secondaryInfo: {
                                EmptyView()
                            },
                            leftButton: { },
                            rightButton: {
                                PrimaryActionButton(title: "Withdraw again") {
                                    router.popToRoot()
                                }
                            }
                        )
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.top, 10)
                    }
                }
                .frame(height: geometry.size.height, alignment: .top)
            }
            .ignoresSafeArea(.keyboard, edges: .bottom)
        }
        .navigationBarHidden(true)
    }
}

struct WithdrawCashCompleteView_Previews: PreviewProvider {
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
        viewModel.amountText = "500"
        return WithdrawCashCompleteView(viewModel: viewModel)
            .environmentObject(Router())
    }
}

