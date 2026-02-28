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
    @State private var showUexcBanner = true

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .top) {
                Image(.background2Ic)
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
                
                content
                    .frame(height: geometry.size.height, alignment: .top)
            }
            .ignoresSafeArea(.keyboard, edges: .bottom)
        }
        .navigationBarHidden(true)
        .task {
            await viewModel.loadData()
        }
        .toastable()
    }
    
    private var content: some View {
        VStack(spacing: 16) {
            UexNavigationView(title: "Withdraw Cash") {
                router.pop()
            }
            .padding(.horizontal, 23)
            
            PaddedScrollView(
                ignoresSafeArea: false,
                verticalPadding: 0,
                horizontalPadding: DesignSystem.Spacing.xxl
            ) {
                VStack(spacing: 30) {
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
                    VStack(spacing: 5) {
                        KeyValueRowView(
                            title: "Available balance",
                            value: viewModel.availableBalanceText,
                            titleFont: .robotoRegular,
                            valueFont: .robotoRegular,
                            fontSize: .body,
                            showsDivider: true
                        )
                        
                        FeeDetailsSectionView(
                            exchangeRateText: nil,
                            feeOptions: viewModel.feeOptions,
                            totalFeeText: viewModel.totalFeeText,
                            isFeeOptionsEnabled: viewModel.isFeeOptionsEnabled,
                            feeBannerState: viewModel.feeBannerState,
                            showUexcBanner: $showUexcBanner,
                            uexcImageURL: viewModel.uexcLogoUrl,
                            uexcCurrencyCode: "UEXC",
                            onBuyUexc: {
                                let buyVm = BuyCryptoViewModel(preselectedReceiveCryptoCode: "UEXC")
                                buyVm.api = viewModel.api
                                router.push(.buyCrypto(buyVm))
                            }
                        )
                        
                        if let bannerText = viewModel.limitBannerText {
                            VStack(spacing: 10) {
                                WarningBannerView(text: bannerText, style: .compact)
                                
                                PrimaryActionButton(title: "Go to verification") {
                                    
                                }
                            }
                        }
                    }

                    PrimaryActionButton(title: "Review order",
                                        systemImageName: "chevron.right",
                                        isDisabled: viewModel.isReviewOrderDisabled) {
                        guard viewModel.paymentMethodAlertMessage(for: .reviewOrder) == nil else {
                            viewModel.handleMissingPaymentMethod(for: .reviewOrder)
                            return
                        }
                        if viewModel.amountAlertMessage != nil {
                            viewModel.handleMissingAmount()
                            return
                        }
                        router.push(.withdrawCashConfirm(viewModel))
                    }
                    .padding(.top, 8)
                }
            }
        }
    }
    
    
    private var amountField: some View {
        VStack(alignment: .leading, spacing: 4) {
            AmountInputFieldView(
                amountText: $viewModel.amountText,
                title: "",
                currencyCode: ""
            ) {
                viewModel.setMaxAmount()
            }
            if let minText = viewModel.minLimitText, let maxText = viewModel.maxLimitText {
                Text("Min \(minText) – Max \(maxText) \(viewModel.selectedCurrencyCode)")
                    .customFont(font: .robotoRegular, size: .footnote)
                    .foregroundStyle(Color.secondaryText)
            }
        }
        .padding(.top, -20)
    }

}

struct WithdrawCashView_Previews: PreviewProvider {
    static var previews: some View {
        WithdrawCashView(viewModel: WithdrawCashViewModel(api: MockApiManager()))
            .environmentObject(Router())
    }
}
