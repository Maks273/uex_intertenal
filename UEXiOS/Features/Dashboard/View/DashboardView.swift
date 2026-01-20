//
//  DashboardView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 27.11.2025.
//

import SwiftUI

struct DashboardView: View {
    @StateObject private var viewModel: DashboardViewModel
    @StateObject private var exchangeViewModel: ExchangeViewModel
    @Binding private var activeActionSheet: DashboardActionSheetItem?
    @State private var showUexcBanner: Bool = true
    @State private var showRatingOverlay: Bool = false
    @State private var rating: Int = 0
    @State private var ratingNote: String = ""
    @State private var showExpandedChart: Bool = false
    @State private var showFundsOnHold: Bool = false
    private let feedbackType: Int = 2
    
    init(viewModel: DashboardViewModel, activeActionSheet: Binding<DashboardActionSheetItem?> = .constant(nil)) {
        _viewModel = StateObject(wrappedValue: viewModel)
        _exchangeViewModel = StateObject(wrappedValue: ExchangeViewModel(api: viewModel.api))
        _activeActionSheet = activeActionSheet
    }
    
    var body: some View {
        VStack(alignment: .center, spacing: 0) {
            if exchangeViewModel.currentStep > 1 {
                exchangeHeaderView
            }
            
            ZStack(alignment: .bottom) {
                PaddedScrollView(isFixedHeight: true, verticalPadding: 15, horizontalPadding: 15) {
                    VStack(alignment: .center, spacing: 35) {
                        if exchangeViewModel.currentStep <= 1 {
                            headerSection
                        }
                        
                        switch exchangeViewModel.currentStep {
                        case 1:
                            CreateExchangeOrderView(viewModel: exchangeViewModel)
                        case 2:
                            ExchangeConfirmExchangeView(
                                viewModel: exchangeViewModel,
                                showUexcBanner: $showUexcBanner
                            )
                        case 3:
                            ExchangeCompleteView(viewModel: exchangeViewModel)
                        default:
                            EmptyView()
                        }
                        Spacer()
                    }
                    .padding(.bottom, 90)
                }
                
                if exchangeViewModel.currentStep == 1 {
                    depositWithdrawSection
                }
            }
        }
        .task {
            async let loadExchangeCurrencies: Void = exchangeViewModel.loadCurrencies()
            async let loadHeader: Void = viewModel.loadHeaderData()
            _ = await (loadExchangeCurrencies, loadHeader)
        }
        .onChange(of: exchangeViewModel.currentStep) { _ in
            if exchangeViewModel.currentStep == 3 {
                Task {
                    let alreadySubmitted = await exchangeViewModel.checkFeedback(type: feedbackType)
                    showRatingOverlay = !alreadySubmitted
                }
            } else if exchangeViewModel.currentStep == 1 {
                showRatingOverlay = false
                rating = 0
                ratingNote = ""
            }
        }
        .alert("Error", isPresented: Binding(
            get: { exchangeViewModel.errorMessage != nil },
            set: { if !$0 { exchangeViewModel.errorMessage = nil } }
        )) {
            Button("OK") { }
        } message: {
            if let error = exchangeViewModel.errorMessage {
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
                    return await exchangeViewModel.submitFeedback(rating: value, type: feedbackType, description: description)
                }
            )
        }
        .fullScreenCover(isPresented: $showFundsOnHold) {
            FundsOnHoldView(
                viewModel: FundsOnHoldViewModel(api: viewModel.api),
                isPresented: $showFundsOnHold
            )
        }
        .alert("Error", isPresented: $exchangeViewModel.showPDFErrorAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(exchangeViewModel.pdfErrorMessage ?? "Failed to download PDF. Please try again.")
        }
    }
    
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: showExpandedChart ? 12 : 0) {
            TotalBalanceHeaderView(
                title: "Total Balance",
                amountText: viewModel.totalBalanceText,
                onHoldText: viewModel.onHoldText,
                chartContent: BalanceLineChartView(points: viewModel.balanceHistory)
                    .frame(width: 64, height: 46),
                isExpanded: showExpandedChart,
                onToggleBalance: {
                    viewModel.toggleBalanceVisibility()
                },
                onExpand: {
                    withAnimation(.easeInOut) {
                        showExpandedChart.toggle()
                    }
                },
                onHoldTap: {
                    showFundsOnHold = true
                }
            )

            if showExpandedChart {
                BalanceHistoryInlineView(
                    viewModel: viewModel,
                    onCollapse: {
                        withAnimation(.easeInOut) {
                            showExpandedChart = false
                        }
                    },
                    showsCollapseButton: true
                )
            }
        }
        .padding(.horizontal, 23)
        .padding(.top, 20)
        .frame(height: showExpandedChart ? nil : 115, alignment: .topLeading)
    }
    
    private var depositWithdrawSection: some View {
        HStack(alignment: .center, spacing: 14) {
            actionButton(title: "Deposit", icon: Image(.arrowLeftdownWhiteIc)) {
                withAnimation(.easeInOut) {
                    activeActionSheet = .deposit
                }
            }
            actionButton(title: "Withdraw", icon: Image(.withdrawDashboardIc)) {
                withAnimation(.easeInOut) {
                    activeActionSheet = .withdraw
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 28)
        .padding(.bottom, TabBarView.height + 10)
    }
    
    private func actionButton(title: String, icon: Image, action: @escaping () -> Void) -> some View {
        Button {
            action()
        } label: {
            HStack(alignment: .center, spacing: 5) {
                icon
                    .resizable()
                    .frame(width: 20, height: 20)
                
                
                Text(title)
                    .customFont(font: .robotoBold, sizeValue: 16)
            }
            .foregroundStyle(.primaryText)
            .frame(maxWidth: .infinity)
            .frame(height: 40)
            .background(.white.opacity(0.12))
            .cornerRadius(15)
        }
    }

    private var exchangeHeaderView: some View {
        HStack(spacing: 12) {
            RoundIconButton(
                image: Image(.backSmallIc),
                imageSize: CGSize(width: 6, height: 16),
            ) {
                if exchangeViewModel.currentStep == 3 {
                    exchangeViewModel.exchangeAgain()
                } else if exchangeViewModel.currentStep > 1 {
                    exchangeViewModel.previousStep()
                }
            }
            .disabled(exchangeViewModel.currentStep == 1)
            .opacity(exchangeViewModel.currentStep == 1 ? 0.4 : 1)
            
            Spacer()
            
            Text(exchangeViewModel.title)
                .customFont(font: .robotoBold, sizeValue: 20)
                .foregroundStyle(.primaryText)
            
            Spacer()
            
            Color.clear
                .frame(width: 40, height: 40)
        }
        .padding(.horizontal, 20)
    }

}

#Preview {
    DashboardView(viewModel: DashboardViewModel(api: MockApiManager()))
}
