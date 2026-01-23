//
//  WithdrawCashView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 23.01.2026.
//

import SwiftUI

struct WithdrawCashView: View {
    @EnvironmentObject var router: Router
    @StateObject var viewModel: WithdrawCashViewModel
    
    var body: some View {
        ZStack {
            Image(.background2Ic)
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
            
            content
        }
        .navigationBarHidden(true)
        .padding(.top, 25)
        .task {
            await viewModel.loadData()
        }
    }
    
    private var content: some View {
        VStack(spacing: 16) {
            UexNavigationView(title: "Withdraw Cash") {
                router.pop()
            }
            
            PaddedScrollView(verticalPadding: 0, horizontalPadding: 20) {
                VStack(spacing: 18) {
                    SelectionFieldView(
                        title: "Choose payment method",
                        value: viewModel.selectedPaymentMethod?.label ?? "",
                        placeholder: "Payment method",
                        variant: .large
                    ) {
                        router.push(.withdrawCashSelectPaymentMethod(viewModel))
                    }
                    
                    SelectionFieldView(
                        title: "Choose currency",
                        value: viewModel.selectedCurrency?.code ?? "",
                        placeholder: "USD",
                        variant: .large
                    ) {
                        router.push(.withdrawCashSelectCurrency(viewModel))
                    }
                    
                    amountField
                    
                    KeyValueRowView(
                        title: "Available balance",
                        value: viewModel.availableBalanceText,
                        titleFont: .robotoRegular,
                        valueFont: .robotoRegular,
                        fontSize: .body,
                        showsDivider: false
                    )
                    
                    FeeDetailsSectionView(
                        exchangeRateText: nil,
                        feeOptions: feeOptions,
                        totalFeeText: viewModel.feeText
                    )
                    
                    FeeBannerView(
                        text: "Pay fees in UEXC and save on exchange costs.",
                        imageURL: viewModel.uexcLogoUrl,
                        currencyCode: "UEXC",
                        showsClose: false,
                        showsBuyButton: false
                    )
                    
                    Button {
                        router.push(.withdrawCashConfirm(viewModel))
                    } label: {
                        HStack {
                            Text("Review order")
                            Image(systemName: "chevron.right")
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.primary)
                    .padding(.top, 8)
                }
            }
        }
    }
    
    
    private var amountField: some View {
        AmountInputFieldView(
            amountText: $viewModel.amountText,
            title: "",
            currencyCode: viewModel.selectedCurrencyCode
        ) {
            viewModel.setMaxAmount()
        }
    }
    
    private var feeOptions: [FeeOptionItem] {
        [
            FeeOptionItem(
                id: "uexc",
                title: FeePaymentOption.uexc.rawValue,
                isSelected: viewModel.selectedFeePayment == .uexc,
                onSelect: { viewModel.selectedFeePayment = .uexc }
            ),
            FeeOptionItem(
                id: "fiat",
                title: FeePaymentOption.usd.rawValue,
                isSelected: viewModel.selectedFeePayment == .usd,
                onSelect: { viewModel.selectedFeePayment = .usd }
            )
        ]
    }
}

struct WithdrawCashView_Previews: PreviewProvider {
    static var previews: some View {
        WithdrawCashView(viewModel: WithdrawCashViewModel(api: MockApiManager()))
            .environmentObject(Router())
    }
}

