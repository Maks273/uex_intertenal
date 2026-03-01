//
//  ExchangeConfirmView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 21.01.2026.
//

import SwiftUI

struct ExchangeConfirmView: View {
    @EnvironmentObject private var router: Router
    @StateObject private var viewModel: ExchangeViewModel
    
    init(viewModel: ExchangeViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }
    
    var body: some View {
        VStack(alignment: .center, spacing: 15) {
            headerView
            
            PaddedScrollView(isFixedHeight: true, verticalPadding: 0, horizontalPadding: 0) {
                VStack(alignment: .center, spacing: 10) {
                    ExchangeConfirmExchangeView(
                        viewModel: viewModel,
                        showUexcBanner: $viewModel.showUexcBanner,
                        onConfirm: {
                            viewModel.nextStep()
                        },
                        onBuyUexc: {
                            let buyViewModel = ExchangeViewModel(api: viewModel.api)
                            buyViewModel.configurePreselectedCurrencies(
                                fromCode: viewModel.selectedFromCurrency?.code ?? "USD",
                                toCode: "UEXC"
                            )
                            buyViewModel.setFeeOtherCurrency(false)
                            router.push(.exchangeCreate(buyViewModel))
                        }
                    )
                    
                    Spacer()
                }
            }
        }
        .padding(.horizontal, 20)
        .onAppear {
            if viewModel.currentStep < 2 {
                viewModel.nextStep()
            }
        }
        .onChange(of: viewModel.currentStep) { _ in
            if viewModel.currentStep == 3 {
                router.push(.exchangeComplete(viewModel))
            }
        }
        .toastable()
        .background(
            Image(.background2Ic)
                .resizable()
                .ignoresSafeArea()
                .scaledToFill()
        )
        .overlay {
            if viewModel.showTwoFactorOverlay {
                TwoFactorWithdrawOverlay(
                    onCancel: { viewModel.showTwoFactorOverlay = false },
                    onVerifyAndConfirm: { twoFactorCode in
                        viewModel.showTwoFactorOverlay = false
                        viewModel.createExchange(oneTimePassword: twoFactorCode)
                    }
                )
            }
        }
    }
    
    private var headerView: some View {
        UexNavigationView(title: viewModel.title) {
            viewModel.previousStep()
            router.pop()
        }
    }
}

#Preview {
    ExchangeConfirmView(viewModel: ExchangeViewModel(api: MockApiManager()))
}
