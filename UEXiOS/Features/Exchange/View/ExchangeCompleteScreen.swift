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
                        onExchangeAgain: {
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
        .alert("Error", isPresented: $viewModel.showPDFErrorAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(viewModel.pdfErrorMessage ?? "Failed to download PDF. Please try again.")
        }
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
                viewModel.exchangeAgain()
                router.pop(count: 2)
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
    ExchangeCompleteScreen(viewModel: ExchangeViewModel(api: MockApiManager()))
}

