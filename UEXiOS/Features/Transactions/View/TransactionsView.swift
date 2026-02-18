//
//  TransactionsView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 01.12.2025.
//

import SwiftUI

struct TransactionsView: View {
    @StateObject private var viewModel: TransactionsViewModel
    
    init(viewModel: TransactionsViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 16) {
                Text("History of transactions")
                    .customFont(font: .robotoBold, size: .title2)
                    .foregroundStyle(.primaryText)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity, alignment: .center)
                
                CustomHorizontalSelector(
                    options: TimelineTransactionInterval.allCases,
                    selectedOption: viewModel.interval,
                    baseLineHorizontalInset: -25,
                    title: { $0.rawValue },
                    onSelect: { option in
                        withAnimation(.easeInOut) {
                            viewModel.handleIntervalSelection(option)
                        }
                    }
                )
                .padding(.vertical, 10)
            }
            .padding(.horizontal, 25)
            
            HStack(spacing: 8) {
                FilterPillButton(
                    title: viewModel.selectedCurrencyFilter,
                    onTap: {
                        Task {
                            await viewModel.openFilterSheet(.currency)
                        }
                    }
                )
                
                FilterPillButton(
                    title: viewModel.selectedStatusFilter,
                    onTap: {
                        Task {
                            await viewModel.openFilterSheet(.status)
                        }
                    }
                )
                
                FilterPillButton(
                    title: viewModel.selectedTypeFilter,
                    onTap: {
                        Task {
                            await viewModel.openFilterSheet(.type)
                        }
                    }
                )
            }
            .padding(.horizontal, 23)
            
            ScrollView {
                if viewModel.isRefreshing {
                    TwoCircleSpinner(
                        size: 48,
                        lineWidth: 8,
                        bgColor: Color.gray.opacity(0.3),
                        highlightColor: Color.blue
                    )
                        .frame(height: 60)
                }
                
                LazyVStack(spacing: 12) {
                    if viewModel.transactions.isEmpty && viewModel.loadingState == .success && !viewModel.isRefreshing {
                        EmptyStateView(
                            icon: Image(.exchangeIc),
                            title: "Your transactions will appear here",
                            subtitle: "All your transactions will be displayed on this page as soon as you start making transactions",
                            iconStyle: .accentRoundedBackground
                        )
                        .padding(.vertical, 58)
                    } else if viewModel.loadingState == .loading && viewModel.transactions.isEmpty && !viewModel.isRefreshing {
                        Color.clear
                            .frame(height: 120)
                    } else {
                        ForEach(Array(viewModel.transactions.enumerated()), id: \.element.id) { index, transaction in
                            TransactionItemView(
                                transaction: transaction,
                                iconSVG: viewModel.getTransactionTypeSVG(for: transaction.transactionType),
                                amountText: viewModel.transactionAmountText(transaction),
                                onTap: { viewModel.selectTransaction(transaction) }
                            )
                            .onAppear {
                                if index == viewModel.transactions.count - 3 {
                                    Task {
                                        await viewModel.loadNextPage()
                                    }
                                }
                            }
                        }
                        
                        if viewModel.isLoadingNextPage {
                            TwoCircleSpinner(
                                size: 48,
                                lineWidth: 8,
                                bgColor: Color.gray.opacity(0.3),
                                highlightColor: Color.blue
                            )
                                .frame(height: 60)
                        }
                    }
                }
                .padding(.horizontal, 23)
                .padding(.bottom, TabBarView.height + 10)
            }
            .refreshable {
                await viewModel.refreshTransactions()
            }
            .overlay {
                if viewModel.loadingState == .loading && viewModel.transactions.isEmpty && !viewModel.isRefreshing {
                    Color.clear
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .overlay {
                            TwoCircleSpinner(
                                size: 48,
                                lineWidth: 8,
                                bgColor: Color.gray.opacity(0.3),
                                highlightColor: Color.blue
                            )
                        }
                }
            }
            .task {
                await viewModel.loadInitialDataIfNeeded()
            }
        }
        .background(
            Image(.backgraundIc)
                .resizable()
                .ignoresSafeArea()
        )
        .overlay {
            if viewModel.showDateRangePicker {
                DateRangePickerView(
                    isPresented: $viewModel.showDateRangePicker,
                    dateFrom: $viewModel.dateFrom,
                    dateTo: $viewModel.dateTo,
                    onApply: {
                        viewModel.applyDateRange()
                    }
                )
                .transition(.opacity)
            }
            
        }
        .fullScreenCover(isPresented: $viewModel.navigateToDetails) {
            if let transaction = viewModel.selectedTransaction {
                TransactionDetailsView(
                    viewModel: TransactionDetailsViewModel(api: viewModel.api, transaction: transaction),
                    isPresented: $viewModel.navigateToDetails
                )
            }
        }
        .fullScreenCover(isPresented: Binding(
            get: { viewModel.activeFilterSheet != nil },
            set: { isPresented in
                if !isPresented {
                    viewModel.activeFilterSheet = nil
//                    NotificationCenter.default.post(name: .hideTopBar, object: nil)
                }
            }
        )) {
            if let activeSheet = viewModel.activeFilterSheet {
                switch activeSheet {
                case .currency:
                    CurrencyPickerPopoverView(
                        currencies: viewModel.availableCurrencies,
                        selectedCurrency: viewModel.selectedCurrencyOption,
                        onSelect: { currency in
                            viewModel.selectedCurrencyOption = currency
                        },
                        onDismiss: { viewModel.activeFilterSheet = nil },
                        title: activeSheet.title,
                        headerTitle: activeSheet.headerTitle,
                        searchPlaceholder: "Search",
                        showsIcon: true,
                        showsHeaderTitle: true,
                        showsTopBarOnDismiss: false,
                        onRefresh: {
                            await viewModel.loadCurrencies()
                        },
                        headerOption: viewModel.headerCurrencyOption
                    )
                case .status:
                    CurrencyPickerPopoverView(
                        currencies: viewModel.statusPickerOptions,
                        selectedCurrency: viewModel.selectedStatusOption,
                        onSelect: { status in
                            viewModel.selectedStatusOption = status
                        },
                        onDismiss: { viewModel.activeFilterSheet = nil },
                        title: activeSheet.title,
                        headerTitle: activeSheet.headerTitle,
                        searchPlaceholder: "Search",
                        showsIcon: false,
                        showsHeaderTitle: true,
                        showsTopBarOnDismiss: false,
                        onRefresh: {
                            await viewModel.loadMetadata()
                        },
                        headerOption: viewModel.headerStatusOption
                    )
                case .type:
                    CurrencyPickerPopoverView(
                        currencies: viewModel.typePickerOptions,
                        selectedCurrency: viewModel.selectedTypeOption,
                        onSelect: { type in
                            viewModel.selectedTypeOption = type
                        },
                        onDismiss: { viewModel.activeFilterSheet = nil },
                        title: activeSheet.title,
                        headerTitle: activeSheet.headerTitle,
                        searchPlaceholder: "Search",
                        showsIcon: false,
                        showsHeaderTitle: true,
                        showsTopBarOnDismiss: false,
                        onRefresh: {
                            await viewModel.loadMetadata()
                        },
                        headerOption: viewModel.headerTypeOption
                    )
                }
            }
        }
        .navigationBarBackButtonHidden(true)
    }
    
}

#Preview {
    TransactionsView(viewModel: TransactionsViewModel(api: MockApiManager()))
}

private enum ScrollOffsetPreferenceKey: PreferenceKey {
    static var defaultValue: CGFloat = .zero
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}
