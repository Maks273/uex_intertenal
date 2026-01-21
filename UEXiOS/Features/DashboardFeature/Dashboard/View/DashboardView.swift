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
    
    init(viewModel: DashboardViewModel, activeActionSheet: Binding<DashboardActionSheetItem?> = .constant(nil)) {
        _viewModel = StateObject(wrappedValue: viewModel)
        _exchangeViewModel = StateObject(wrappedValue: ExchangeViewModel(api: viewModel.api))
        _activeActionSheet = activeActionSheet
    }
    
    var body: some View {
        PaddedScrollView(isFixedHeight: true, verticalPadding: 15, horizontalPadding: 15) {
            VStack(alignment: .center, spacing: 35) {
                headerSection
                
                CreateExchangeOrderView(viewModel: exchangeViewModel)
                
                Spacer()
            }
        }
        .overlay(alignment: .bottom, content: {
            depositWithdrawSection
        })
        .task {
            async let loadExchangeCurrencies: Void = exchangeViewModel.loadCurrencies()
            async let loadHeader: Void = viewModel.loadHeaderData()
            _ = await (loadExchangeCurrencies, loadHeader)
        }
        .onChange(of: exchangeViewModel.currentStep) { _ in
            Task {
                await viewModel.handleExchangeStepChange(
                    currentStep: exchangeViewModel.currentStep,
                    checkFeedback: {
                        await exchangeViewModel.checkFeedback(type: viewModel.feedbackType)
                    }
                )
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
        .fullScreenCover(isPresented: $viewModel.showRatingOverlay) {
            ExchangeRatingOverlay(
                isPresented: $viewModel.showRatingOverlay,
                rating: $viewModel.rating,
                note: $viewModel.ratingNote,
                onSubmit: { value, note in
                    let description = note.isEmpty ? nil : note
                    return await exchangeViewModel.submitFeedback(
                        rating: value,
                        type: viewModel.feedbackType,
                        description: description
                    )
                }
            )
        }
        .fullScreenCover(isPresented: $viewModel.showFundsOnHold) {
            FundsOnHoldView(
                viewModel: FundsOnHoldViewModel(api: viewModel.api),
                isPresented: $viewModel.showFundsOnHold
            )
        }
        .alert("Error", isPresented: $exchangeViewModel.showPDFErrorAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(exchangeViewModel.pdfErrorMessage ?? "Failed to download PDF. Please try again.")
        }
    }
    
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: viewModel.showExpandedChart ? 12 : 0) {
            TotalBalanceHeaderView(
                title: "Total Balance",
                amountText: viewModel.totalBalanceText,
                onHoldText: viewModel.onHoldText,
                chartContent: BalanceLineChartView(points: viewModel.balanceHistory)
                    .frame(width: 64, height: 46),
                isExpanded: viewModel.showExpandedChart,
                onToggleBalance: {
                    viewModel.toggleBalanceVisibility()
                },
                onExpand: {
                    withAnimation(.easeInOut) {
                        viewModel.toggleExpandedChart()
                    }
                },
                onHoldTap: {
                    viewModel.presentFundsOnHold()
                }
            )

            if viewModel.showExpandedChart {
                BalanceHistoryInlineView(
                    viewModel: viewModel,
                    onCollapse: {
                        withAnimation(.easeInOut) {
                            viewModel.collapseExpandedChart()
                        }
                    },
                    showsCollapseButton: true
                )
            }
        }
        .padding(.horizontal, 23)
        .padding(.top, 20)
        .frame(height: viewModel.showExpandedChart ? nil : 115, alignment: .topLeading)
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
                    .customFont(font: .robotoBold, size: .headline)
            }
            .foregroundStyle(.primaryText)
            .frame(maxWidth: .infinity)
            .frame(height: 40)
            .background(
                ZStack {
                    VisualEffectView(effect: UIBlurEffect(style: .systemUltraThinMaterialDark))
                }
            )
            .clipShape(RoundedRectangle(cornerRadius: 15))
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
                .customFont(font: .robotoBold, size: .title2)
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
