//
//  ExchangeView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 02.12.2025.
//

import SwiftUI

struct ExchangeView: View {
    @EnvironmentObject private var router: Router
    @StateObject private var viewModel: ExchangeViewModel
    @State private var showUexcBanner: Bool = true
    @State private var showRatingOverlay: Bool = false
    @State private var rating: Int = 0
    @State private var ratingNote: String = ""
    private let feedbackType: Int = 2
    
    init(viewModel: ExchangeViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }
    
    var body: some View {
        VStack(alignment: .center, spacing: 15) {
            headerView
            
            PaddedScrollView(isFixedHeight: true, verticalPadding: 0, horizontalPadding: 0) {
                VStack(alignment: .center, spacing: 10) {
                    switch viewModel.currentStep {
                    case 1:
                        CreateExchangeOrderView(viewModel: viewModel)
                    case 2:
                        ExchangeConfirmExchangeView(
                            viewModel: viewModel,
                            showUexcBanner: $showUexcBanner
                        )
                    case 3:
                        ExchangeCompleteView(viewModel: viewModel)
                    default: EmptyView()
                    }
                    
                    Spacer()
                }
            }
        }
        .padding(.horizontal, 20)
        .task {
            await viewModel.loadCurrencies()
        }
        .onAppear {
//            NotificationCenter.default.post(name: .hideTabBar, object: nil)
//            NotificationCenter.default.post(name: .hideTopBar, object: nil)
        }
        .onDisappear {
//            NotificationCenter.default.post(name: .showTabBar, object: nil)
//            NotificationCenter.default.post(name: .showTopBar, object: nil)
        }
        .onChange(of: viewModel.currentStep) { _ in
            if viewModel.currentStep == 3 {
                Task {
                    let alreadySubmitted = await viewModel.checkFeedback(type: feedbackType)
                    showRatingOverlay = !alreadySubmitted
                }
            } else if viewModel.currentStep == 1 {
                showRatingOverlay = false
                rating = 0
                ratingNote = ""
            }
        }
        .onChange(of: showRatingOverlay) { _ in
            updateChromeVisibility()
        }
        .alert("Error", isPresented: Binding(
            get: { viewModel.errorMessage != nil },
            set: { if !$0 { viewModel.errorMessage = nil } }
        )) {
            Button("OK") { }
        } message: {
            if let error = viewModel.errorMessage {
                Text(error)
            }
        }
        .fullScreenCover(isPresented: $showRatingOverlay) {
            ExchangeRatingOverlay(
                isPresented: $showRatingOverlay,
                rating: $rating,
                note: $ratingNote,
                onSubmit: { value, note in
                    let description = note.isEmpty ? nil : note
                    return await viewModel.submitFeedback(rating: value, type: feedbackType, description: description)
                }
            )
        }
        .alert("Error", isPresented: $viewModel.showPDFErrorAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(viewModel.pdfErrorMessage ?? "Failed to download PDF. Please try again.")
        }
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Done") {
                    hideKeyboard()
                }
            }
        }
    }

    // MARK: - Step Views
    private var headerView: some View {
        HStack(spacing: 12) {
            RoundIconButton(
                image: Image(.backSmallIc),
                imageSize: CGSize(width: 6, height: 16),
            ) {
                router.pop()
                if viewModel.currentStep == 3 {
                    viewModel.exchangeAgain()
                } else if viewModel.currentStep > 1 {
                    viewModel.previousStep()
                } else {
//                    NotificationCenter.default.post(name: .navigateToDashboard, object: nil)
                }
            }
            
            Spacer()
            
            Text(viewModel.title)
                .customFont(font: .robotoBold, sizeValue: 20)
                .foregroundStyle(.primaryText)
            
            Spacer()
            
            Color.clear
                .frame(width: 40, height: 40)
        }
    }

    private func updateChromeVisibility() {
        if showRatingOverlay {
//            NotificationCenter.default.post(name: .hideTabBar, object: nil)
//            NotificationCenter.default.post(name: .hideTopBar, object: nil)
        }
    }

    
}

// MARK: - Preview
#Preview {
    ExchangeView(viewModel: ExchangeViewModel(api: MockApiManager()))
}


