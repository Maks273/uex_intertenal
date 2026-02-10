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
                        NoTransactionsView
                            .padding(.vertical, 58)
                    } else if viewModel.loadingState == .loading && viewModel.transactions.isEmpty && !viewModel.isRefreshing {
                        Color.clear
                            .frame(height: 120)
                    } else {
                        ForEach(Array(viewModel.transactions.enumerated()), id: \.element.id) { index, transaction in
                            TransactionItemView(transaction: transaction, viewModel: viewModel) { tr in
                                viewModel.selectTransaction(tr)
                            }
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
    
    var NoTransactionsView: some View {
        VStack(alignment: .center, spacing: 10) {
            Image(.exchangeIc)
                .renderingMode(.template)
                .foregroundStyle(.primaryBlue)
                .padding(.all, 8)
                .background(Color(hex: "#00408A").opacity(0.15))
                .clipShape(RoundedRectangle(cornerRadius: 15))
                .padding(.bottom, 5)
            
            Text("Your transactions will appear here")
                .customFont(font: .robotoBold, size: .headline)
                .foregroundColor(.primaryText)
            
            Text("All your transactions will be displayed on this page as soon as you start making transactions")
                .customFont(font: .robotoRegular, size: .body)
                .foregroundColor(.primaryText)
                .multilineTextAlignment(.center)
        }
        .padding(.horizontal, 30)
    }
    
    func TransactionItemView(transaction: Transaction, viewModel: TransactionsViewModel, onDetailsTap: @escaping (_ transaction: Transaction) -> Void) -> some View {
        Button {
            onDetailsTap(transaction)
        } label: {
            HStack(alignment: .center, spacing: 12) {
                if let svg = viewModel.getTransactionTypeSVG(for: transaction.transactionType) {
                        SVGView(svgString: svg)
                            .frame(width: 34, height: 34)
                            .foregroundStyle(Color.white)
                            .tint(Color.white)
                    } else {
                        Circle()
                            .fill(Color.white.opacity(0.08))
                            .frame(width: 34, height: 34)
                    }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(transaction.currency.code)
                        .customFont(font: .robotoBold, size: .body)
                        .foregroundStyle(.primaryText)
                    
                    Text(transaction.formattedDate)
                        .customFont(font: .robotoRegular, size: .footnote)
                        .foregroundStyle(.tertiaryText)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text(viewModel.transactionAmountText(transaction))
                        .customFont(font: .robotoBold, size: .body)
                        .foregroundStyle(.primaryText)
                        .lineLimit(1)
                        .minimumScaleFactor(0.85)
                    
                    Text(transaction.status.capitalized)
                        .customFont(font: .robotoRegular, size: .footnote)
                        .foregroundStyle(transaction.statusColor)
                }
                
                Image(.arrowForwardIc)
                    .renderingMode(.template)
                    .foregroundStyle(.primaryText)
                    .padding(.leading, 6)
            }
            .padding(.horizontal, 15)
            .padding(.vertical, 15)
            .background(.white.opacity(0.08))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay {
                RoundedRectangle(cornerRadius: 15)
                    .inset(by: 0.5)
                    .stroke(.primaryGreen.opacity(0.1), lineWidth: 1)
            }
        }
        .buttonStyle(PlainButtonStyle())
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
