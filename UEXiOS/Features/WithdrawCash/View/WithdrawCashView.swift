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
    @State private var showPaymentMethodAlert = false
    @State private var showAmountAlert = false
    
    var body: some View {
        ZStack {
            Image(.background2Ic)
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
            
            content
        }
        .navigationBarHidden(true)
        .padding(.top, 35)
        .task {
            await viewModel.loadData()
        }
    }
    
    private var content: some View {
        VStack(spacing: 16) {
            UexNavigationView(title: "Withdraw Cash") {
                router.pop()
            }
            
            PaddedScrollView(verticalPadding: 0, horizontalPadding: DesignSystem.Spacing.xxl) {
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
                            feeOptions: feeOptions,
                            totalFeeText: viewModel.feeText,
                            isFeeOptionsEnabled: false
                        )
                        
                        if viewModel.shouldShowFeeBanner {
                            FeeBannerView(
                                text: "Pay fees in UEXC and save on exchange costs.",
                                imageURL: viewModel.uexcLogoUrl,
                                currencyCode: "UEXC",
                                showsClose: true,
                                showsBuyButton: false
                            )
                        }
                        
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
                                        isDisabled: viewModel.isLimitExceeded) {
                        guard viewModel.selectedPaymentMethod != nil else {
                            showPaymentMethodAlert = true
                            return
                        }
                        guard isValidAmount else {
                            showAmountAlert = true
                            return
                        }
                        router.push(.withdrawCashConfirm(viewModel))
                    }
                    .padding(.top, 8)
                }
            }
        }
        //.padding(.top, 15)
        .alert("", isPresented: $showPaymentMethodAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("Please choose a payment method before continuing.")
        }
        .alert("", isPresented: $showAmountAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("Please enter an amount before continuing.")
        }
    }

    private var isValidAmount: Bool {
        let trimmed = viewModel.amountText.replacingOccurrences(of: " ", with: "")
        guard !trimmed.isEmpty else { return false }
        let sanitized = trimmed.replacingOccurrences(of: ",", with: "")
        let decimal = Decimal(string: sanitized, locale: Locale(identifier: "en_US_POSIX")) ?? 0
        return decimal > 0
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


