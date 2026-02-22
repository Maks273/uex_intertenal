//
//  DepositCashView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 23.01.2026.
//

import SwiftUI

struct DepositCashView: View {
    @EnvironmentObject var router: Router
    @StateObject var viewModel: DepositCashViewModel
    
    var body: some View {
        ZStack {
            Image(.background2Ic)
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
            
            content
        }
        .navigationBarHidden(true)
        .task(id: viewModel.selectedCurrencyId) {
            await viewModel.loadCurrencies()
            await viewModel.loadPaymentMethods(force: true, setPreference: false)
        }
        .onChange(of: viewModel.selectedCurrency?.currencyId) { _, _ in
            Task { await viewModel.loadPaymentMethods(force: true, setPreference: false) }
        }
    }
    
    private var content: some View {
        VStack(spacing: 16) {
            UexNavigationView(title: "Deposit Cash") {
                router.pop()
            }
            .padding(.horizontal, 23)
            
            PaddedScrollView(verticalPadding: 0, horizontalPadding: 20) {
                VStack(spacing: 18) {
                    SelectionFieldView(
                        title: "Choose payment method",
                        value: viewModel.selectedPaymentMethodTitle,
                        placeholder: "Payment method",
                        variant: .large
                    ) {
                        router.push(.depositCashSelectPaymentMethod(viewModel))
                    }
                    
                    SelectionFieldView(
                        title: "Choose currency",
                        value: viewModel.selectedCurrency?.code ?? "",
                        placeholder: "USD",
                        variant: .large
                    ) {
                        router.push(.depositCashSelectCurrency(viewModel))
                    }
                    
                    amountField
                    
                    KeyValueRowView(
                        title: "Available balance",
                        value: viewModel.availableBalanceText,
                        titleFont: .robotoRegular,
                        valueFont: .robotoRegular,
                        fontSize: .body,
                        showsDivider: true
                    )
                    
                    KeyValueRowView(
                        title: "Total fee",
                        value: viewModel.feeText,
                        titleFont: .robotoRegular,
                        valueFont: .robotoRegular,
                        fontSize: .body,
                        showsDivider: false
                    )
                    
                    PrimaryActionButton(title: "Review order", systemImageName: "chevron.right") {
                        router.push(.depositCashConfirm(viewModel))
                    }
                    .padding(.top, 8)
                }
            }
        }
        .padding(.top, 35)
    }
    
    // SelectionFieldView is now reused across screens.
    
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

struct DepositCashView_Previews: PreviewProvider {
    static var previews: some View {
        DepositCashView(viewModel: DepositCashViewModel(api: MockApiManager()))
            .environmentObject(Router())
    }
}

