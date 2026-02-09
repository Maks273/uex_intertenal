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
    }
    
    private var headerView: some View {
        HStack(spacing: 12) {
            RoundIconButton(
                image: Image(.backSmallIc),
                imageSize: CGSize(width: 6, height: 16),
            ) {
                viewModel.previousStep()
                router.pop()
            }
            
            Spacer()
            
            Text(viewModel.title)
                .customFont(font: .robotoBold, size: .title2)
                .foregroundStyle(.primaryText)
            
            Spacer()
            
            Color.clear
                .frame(width: 40, height: 40)
        }
    }
}

#Preview {
    ExchangeConfirmView(viewModel: ExchangeViewModel(api: MockApiManager()))
}
