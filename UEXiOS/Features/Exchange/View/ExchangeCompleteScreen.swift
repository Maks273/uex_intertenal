//
//  ExchangeCompleteScreen.swift
//  UEXiOS
//
//  Created by Maks Paidych on 21.01.2026.
//

import SwiftUI

struct ExchangeCompleteScreen: View {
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
                    ExchangeCompleteView(
                        viewModel: viewModel,
                        onExchangeAgain: viewModel.purchaseCompleteDisplay != nil
                            ? { router.popToRoot() }
                            : {
                                viewModel.exchangeAgain()
                                router.pop(count: 2)
                            }
                    )
                    
                    Spacer()
                }
            }
        }
        .padding(.horizontal, 20)
        .onChange(of: viewModel.currentStep) { _ in
            Task {
                await viewModel.handleStepChange()
            }
        }
        .overlay {
            if viewModel.showRatingOverlay {
                ExchangeRatingOverlay(
                    isPresented: $viewModel.showRatingOverlay,
                    rating: $viewModel.rating,
                    note: $viewModel.ratingNote,
                    onSubmit: { value, note in
                        let description = note.isEmpty ? nil : note
                        return await viewModel.submitFeedback(
                            rating: value,
                            type: viewModel.feedbackType,
                            description: description
                        )
                    }
                )
                .transition(.opacity)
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
        UexNavigationView(title: viewModel.title) {
            if viewModel.purchaseCompleteDisplay != nil {
                router.popToRoot()
            } else {
                viewModel.exchangeAgain()
                router.pop(count: 2)
            }
        }
    }
}

#Preview {
    ExchangeCompleteScreen(viewModel: ExchangeViewModel(api: MockApiManager()))
}
