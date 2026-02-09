//
//  ExchangeCreateView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 21.01.2026.
//

import SwiftUI

struct ExchangeCreateView: View {
    @EnvironmentObject private var router: Router
    @Environment(\.hasKeyboardDoneToolbarHost) private var hasKeyboardDoneToolbarHost
    @StateObject private var viewModel: ExchangeViewModel
    
    init(viewModel: ExchangeViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }
    
    var body: some View {
        let content =
        VStack(alignment: .center, spacing: 15) {
            headerView
            
            PaddedScrollView(isFixedHeight: true, verticalPadding: 0, horizontalPadding: 0) {
                VStack(alignment: .center, spacing: 10) {
                    CreateExchangeOrderView(
                        viewModel: viewModel,
                        onReviewOrder: {
                            let previousStep = viewModel.currentStep
                            viewModel.nextStep()
                            if viewModel.currentStep > previousStep {
                                router.push(.exchangeConfirm(viewModel))
                            }
                        }
                    )
                    
                    Spacer()
                }
            }
        }
        .padding(.horizontal, 20)
        .task {
            await viewModel.loadCurrencies()
        }
        .toastable()
        .background(
            Image(.background2Ic)
                .resizable()
                .ignoresSafeArea()
                .scaledToFill()
        )

        if hasKeyboardDoneToolbarHost {
            content
        } else {
            content
                .environment(\.hasKeyboardDoneToolbarHost, true)
                .toolbar {
                    ToolbarItemGroup(placement: .keyboard) {
                        Spacer()
                        Button("Done") {
                            hideKeyboard()
                        }
                    }
                }
        }
    }
    
    private var headerView: some View {
        HStack(spacing: 12) {
            RoundIconButton(
                image: Image(.backSmallIc),
                imageSize: CGSize(width: 6, height: 16),
            ) {
                router.pop()
                viewModel.exchangeAgain()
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
    ExchangeCreateView(viewModel: ExchangeViewModel(api: MockApiManager()))
}
