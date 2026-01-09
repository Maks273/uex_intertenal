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
        VStack(alignment: .leading, spacing: 10) {
            ZStack(alignment: .bottom) {
                Rectangle()
                    .frame(height: 1)
                    .foregroundStyle(Color(hex: "#42A8D1").opacity(0.15))
                
                VStack(alignment: .leading, spacing: 30) {
                    Text("History of\ntransactions".uppercased())
                        .customFont(font: .robotoBold, size: .titleXL)
                        .foregroundStyle(.primaryText)
                        .kerning(1.25)
                    
                    HStack(spacing: 12) {
                        ForEach(TimelineTransactionInterval.allCases, id: \.self) { option in
                            Button {
                                withAnimation(.easeInOut) {
                                    if option == .four {
                                        // Show date range picker
                                        viewModel.showDateRangePicker = true
                                    } else {
                                        // Reset date range and apply interval
                                        viewModel.dateFrom = nil
                                        viewModel.dateTo = nil
                                        viewModel.interval = option
                                        Task {
                                            await viewModel.refreshTransactions()
                                        }
                                    }
                                }
                            } label: {
                                VStack(alignment: .center, spacing: 10) {
                                    Text(option.rawValue)
                                        .customFont(font: .robotoRegular, size: .headline)
                                        .foregroundColor(viewModel.interval == option ? .primaryBlue : .tertiaryText)
                                    
                                    Rectangle()
                                        .frame(height: 1)
                                        .foregroundStyle(viewModel.interval == option ? .primaryBlue : .clear)
                                        .padding(.horizontal, 15)
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, 25)
            }
            
            HStack {
                Spacer()
                
                Button {
                    viewModel.toggleFilter()
                } label: {
                    HStack(alignment: .center, spacing: 10) {
                        Text("Filter")
                            .customFont(font: .robotoRegular, size: .headline)
                        
                        Image(viewModel.isFilterOpened ? .closeIc : .filterIc)
                            .renderingMode(.template)
                            .resizable()
                            .frame(width: 20, height: 20, alignment: .center)
                    }
                    .foregroundStyle(viewModel.isFilterOpened ? .primaryBlue : .primaryText)
                    .padding(.vertical, viewModel.isFilterOpened ? 7.5 : 0)
                    .padding(.horizontal, viewModel.isFilterOpened ? 20 : 0)
                    .background(viewModel.isFilterOpened ? .white.opacity(0.1) : .clear)
                    .clipShape(RoundedRectangle(cornerRadius: 35))
                }
            }
            .padding(.trailing, 25)
            
            // Filter options
            if viewModel.isFilterOpened {
                VStack(alignment: .leading, spacing: 12) {
                    // Currency filter
                    FilterDropdownView(
                        title: "All currency",
                        selectedValue: $viewModel.selectedCurrencyFilter,
                        options: viewModel.currencyOptions,
                        onSelectionChanged: {
                            viewModel.applyFilters()
                        }
                    )
                    
                    // Status filter
                    FilterDropdownView(
                        title: "All Status",
                        selectedValue: $viewModel.selectedStatusFilter,
                        options: viewModel.statusOptions,
                        onSelectionChanged: {
                            viewModel.applyFilters()
                        }
                    )
                    
                    // Type filter
                    FilterDropdownView(
                        title: "All Type",
                        selectedValue: $viewModel.selectedTypeFilter,
                        options: viewModel.typeOptions,
                        onSelectionChanged: {
                            viewModel.applyFilters()
                        }
                    )
                }
                .padding(.horizontal, 25)
                .padding(.vertical, 12)
            }
            
            PaddedScrollView(verticalPadding: 0) {
                VStack {
                    if viewModel.transactions.isEmpty && viewModel.loadingState == .success {
                        NoTransactionsView
                            .padding(.vertical, 58)
                    } else if viewModel.loadingState == .loading && viewModel.transactions.isEmpty {
                        ProgressView()
                            .padding(.vertical, 58)
                    } else {
                        ForEach(viewModel.transactions) { transaction in
                            TransactionItemView(transaction: transaction, viewModel: viewModel) { tr in
                                viewModel.selectedTransaction = tr
                                viewModel.navigateToDetails = true
                            }
                        }
                        
                        // Pagination controls
                        if viewModel.lastPage > 1 {
                            VStack(spacing: 10) {
                                // Page numbers with arrows
                                HStack(spacing: 8) {
                                    // Previous button
                                    Button {
                                        Task {
                                            await viewModel.goToPage(viewModel.currentPage - 1)
                                        }
                                    } label: {
                                        Text("<")
                                            .customFont(font: .robotoRegular, size: .body)
                                            .foregroundStyle(viewModel.currentPage > 1 ? .primaryText : .tertiaryText)
                                    }
                                    .disabled(viewModel.currentPage <= 1)
                                    
                                    // Page numbers
                                    ForEach(visiblePageNumbers, id: \.self) { page in
                                        Button {
                                            Task {
                                                await viewModel.goToPage(page)
                                            }
                                        } label: {
                                            Text("\(page)")
                                                .customFont(font: .robotoRegular, size: .body)
                                                .foregroundStyle(viewModel.currentPage == page ? .primaryText : .tertiaryText)
                                                .frame(minWidth: 32, minHeight: 32)
                                                .padding(.horizontal, 8)
                                                .background(viewModel.currentPage == page ? Color.white.opacity(0.2) : Color.clear)
                                                .clipShape(Capsule())
                                        }
                                    }
                                    
                                    // Next button
                                    Button {
                                        Task {
                                            await viewModel.goToPage(viewModel.currentPage + 1)
                                        }
                                    } label: {
                                        Text(">")
                                            .customFont(font: .robotoRegular, size: .body)
                                            .foregroundStyle(viewModel.currentPage < viewModel.lastPage ? .primaryText : .tertiaryText)
                                    }
                                    .disabled(viewModel.currentPage >= viewModel.lastPage)
                                }
                                
                                // Showing text
                                if viewModel.totalCount > 0 {
                                    let from = (viewModel.currentPage - 1) * viewModel.perPage + 1
                                    let to = min(viewModel.currentPage * viewModel.perPage, viewModel.totalCount)
                                    Text("Showing \(from)-\(to) of \(viewModel.totalCount)")
                                        .customFont(font: .robotoRegular, size: .footnote)
                                        .foregroundStyle(.tertiaryText)
                                }
                            }
                            .padding(.top, 20)
                        } else if viewModel.totalCount > 0 {
                            // Show only text if there's only one page
                            let from = (viewModel.currentPage - 1) * viewModel.perPage + 1
                            let to = min(viewModel.currentPage * viewModel.perPage, viewModel.totalCount)
                            Text("Showing \(from)-\(to) of \(viewModel.totalCount)")
                                .customFont(font: .robotoRegular, size: .footnote)
                                .foregroundStyle(.tertiaryText)
                                .padding(.top, 10)
                        }
                    }
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 20)
                .overlay {
                    RoundedRectangle(cornerRadius: 15)
                        .inset(by: 0.5)
                        .stroke(.primaryGreen.opacity(0.1), lineWidth: 1)
                }
            }
            .task {
                // Load metadata and transactions in parallel for better performance
                let needsMetadata = await viewModel.metadata == nil
                let needsTransactions = await viewModel.transactions.isEmpty
                
                async let metadataTask: Void = {
                    if needsMetadata {
                        await viewModel.loadMetadata()
                    }
                }()
                
                async let transactionsTask: Void = {
                    if needsTransactions {
                        await viewModel.loadTransactions()
                    }
                }()
                
                // Wait for both to complete
                await metadataTask
                await transactionsTask
            }
        }
        .overlay {
            if viewModel.navigateToDetails, let transaction = viewModel.selectedTransaction {
                TransactionDetailsView(viewModel: TransactionDetailsViewModel(api: viewModel.api, transaction: transaction), isPresented: $viewModel.navigateToDetails)
                    .transition(.opacity)
            }
            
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
    }
    
    private var visiblePageNumbers: [Int] {
        let current = viewModel.currentPage
        let last = viewModel.lastPage
        var pages: [Int] = []
        
        // Show up to 5 page numbers
        if last <= 5 {
            // Show all pages if 5 or fewer
            pages = Array(1...last)
        } else {
            // Show pages around current page
            if current <= 3 {
                // Show first 5 pages
                pages = Array(1...5)
            } else if current >= last - 2 {
                // Show last 5 pages
                pages = Array((last - 4)...last)
            } else {
                // Show current page with 2 pages on each side
                pages = Array((current - 2)...(current + 2))
            }
        }
        
        return pages
    }
    
    var NoTransactionsView: some View {
        VStack(alignment: .center, spacing: 10) {
            Image(.searchIc)
                .renderingMode(.template)
                .foregroundStyle(.primaryBlue)
                .padding(.all, 8)
                .background(Color(hex: "#00408A").opacity(0.15))
                .clipShape(RoundedRectangle(cornerRadius: 15))
                .padding(.bottom, 5)
            
            Text("No Results Found")
                .customFont(font: .robotoBold, size: .headline)
                .foregroundColor(.primaryText)
            
            Text("Try adjusting your filters or modifying your search term")
                .customFont()
                .foregroundColor(.primaryText)
                .multilineTextAlignment(.center)
        }
    }
    
    func TransactionItemView(transaction: Transaction, viewModel: TransactionsViewModel, onDetailsTap: @escaping (_ transaction: Transaction) -> Void) -> some View {
        Button {
            onDetailsTap(transaction)
        } label: {
            HStack(alignment: .top, spacing: 14.5) {
                // Transaction type image (SVG) - fixed width for alignment
                Group {
                    //if let svgImage = viewModel.getTransactionTypeSVG(for: transaction.transactionType) {
                   //     SVGImageView(svgString: svgImage, size: CGSize(width: 23, height: 23))
                   //         .frame(width: 28, height: 28, alignment: .center)
                   // } else {
                        // Fallback to Assets images
                        transaction.transactionType.getFallbackImage()
                            .frame(width: 28, height: 28)
                            .aspectRatio(contentMode: .fit)
                   // }
                }
                .padding(.all, 3)
                .background(.primaryGreen.opacity(0.1))
                .clipShape(Circle())
                .frame(width: 34, height: 34) // Fixed frame to ensure alignment
                
                VStack(alignment: .leading, spacing: 5) {
                    Text(transaction.transactionType.name)
                        .foregroundStyle(.primaryText)
                    
                    Text(transaction.formattedDate)
                        .foregroundStyle(.primaryText)
                }
                .customFont(font: .robotoRegular, size: .footnote)
                .frame(maxWidth: .infinity, alignment: .leading) // Allow text to take available space
                
                // Currency icon
                RemoteImageView(imageUrl: transaction.currency.logoUrl, currencyCode: transaction.currency.code)
                    .frame(width: 28, height: 28, alignment: .center)
                    .padding(.all, 3)
                    .background(.primaryGreen.opacity(0.1))
                    .clipShape(Circle())
                    .frame(width: 34, height: 34) // Fixed frame to ensure alignment
                
                // Currency amount and status - vertically aligned column
                VStack(alignment: .leading, spacing: 5) {
                    Text(transaction.displayPrice)
                        .customFont(font: .robotoRegular, size: .footnote)
                        .foregroundStyle(.primaryText)
                        .frame(width: 100, alignment: .leading) // Fixed width for currency amount column
                    
                    Text(transaction.status.capitalized)
                        .customFont(font: .robotoRegular, size: .footnote)
                        .foregroundStyle(transaction.statusColor)
                        .frame(width: 100, alignment: .leading) // Fixed width for status column
                }
                .frame(width: 100, alignment: .leading) // Fixed width for entire column
                
                Spacer()
                
                // Arrow icon
                Image(.arrowForwardIc)
                    .padding(.all, 3)
                    .background(.white.opacity(0.1))
                    .clipShape(Circle())
                    .frame(width: 24, height: 24) // Fixed frame for arrow
            }
            .padding(.all, 10)
            .background(.white.opacity(0.1))
            .clipShape(RoundedRectangle(cornerRadius: 10))
        }
        .buttonStyle(PlainButtonStyle()) // Remove default button styling
    }
}

#Preview {
    TransactionsView(viewModel: TransactionsViewModel(api: MockApiManager()))
}
