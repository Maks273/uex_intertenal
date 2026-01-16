//
//  TransactionsView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 01.12.2025.
//

import SwiftUI

struct TransactionsView: View {
    @StateObject private var viewModel: TransactionsViewModel
    @State private var activeFilterSheet: FilterSheetType?
    @State private var currencySearchText: String = ""
    @State private var statusSearchText: String = ""
    @State private var typeSearchText: String = ""
    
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
                
                ZStack(alignment: .bottom) {
                    Rectangle()
                        .frame(height: 1)
                        .foregroundStyle(Color.white.opacity(0.08))
                        .padding(.horizontal, -25)
                    
                    HStack(spacing: 16) {
                        ForEach(TimelineTransactionInterval.allCases, id: \.self) { option in
                            Button {
                                withAnimation(.easeInOut) {
                                    if option == .four {
                                        viewModel.showDateRangePicker = true
                                    } else {
                                        viewModel.dateFrom = nil
                                        viewModel.dateTo = nil
                                        viewModel.interval = option
                                        Task {
                                            await viewModel.refreshTransactions()
                                        }
                                    }
                                }
                            } label: {
                                VStack(alignment: .center, spacing: 8) {
                                    Text(option.rawValue)
                                        .customFont(font: .robotoRegular, sizeValue: 14)
                                        .foregroundColor(viewModel.interval == option ? .primaryBlue : .tertiaryText)
                                    
                                    Rectangle()
                                        .frame(height: 1)
                                        .foregroundStyle(viewModel.interval == option ? .primaryBlue : .clear)
                                        .padding(.horizontal, 6)
                                }
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, 25)
            .padding(.top, 8)
            
            HStack(spacing: 8) {
                FilterPillButton(
                    title: viewModel.selectedCurrencyFilter,
                    onTap: {
                        Task {
                            if viewModel.metadata == nil {
                                await viewModel.loadMetadata()
                            }
                            activeFilterSheet = .currency
                        }
                    }
                )
                
                FilterPillButton(
                    title: viewModel.selectedStatusFilter,
                    onTap: {
                        Task {
                            if viewModel.metadata == nil {
                                await viewModel.loadMetadata()
                            }
                            activeFilterSheet = .status
                        }
                    }
                )
                
                FilterPillButton(
                    title: viewModel.selectedTypeFilter,
                    onTap: {
                        Task {
                            if viewModel.metadata == nil {
                                await viewModel.loadMetadata()
                            }
                            activeFilterSheet = .type
                        }
                    }
                )
            }
            .padding(.horizontal, 23)
            
            PaddedScrollView(verticalPadding: 0) {
                VStack {
                    if viewModel.transactions.isEmpty && viewModel.loadingState == .success {
                        NoTransactionsView
                            .padding(.vertical, 58)
                    } else if viewModel.loadingState == .loading && viewModel.transactions.isEmpty {
                        Color.clear
                            .frame(height: 120)
                    } else {
                        ForEach(viewModel.transactions) { transaction in
                            TransactionItemView(transaction: transaction, viewModel: viewModel) { tr in
                                viewModel.selectedTransaction = tr
                                viewModel.navigateToDetails = true
                            }
                            .onAppear {
                                if transaction.id == viewModel.transactions.last?.id {
                                    Task {
                                        await viewModel.loadNextPage()
                                    }
                                }
                            }
                        }
                        
                        if viewModel.loadingState == .loading && !viewModel.transactions.isEmpty {
                            TwoCircleSpinner(size: 24, lineWidth: 3, bgColor: .white.opacity(0.15), highlightColor: .white)
                                .padding(.vertical, 20)
                        }
                        
                    }
                }
                .padding(.vertical, 20)
                .padding(.bottom, TabBarView.height + 10)
            }
            .overlay(alignment: .center) {
                if viewModel.loadingState == .loading && viewModel.transactions.isEmpty {
                    TwoCircleSpinner(size: 40, lineWidth: 4, bgColor: .white.opacity(0.15), highlightColor: .white)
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
            get: { activeFilterSheet != nil },
            set: { isPresented in
                if !isPresented {
                    activeFilterSheet = nil
                }
            }
        )) {
            if let activeSheet = activeFilterSheet {
                CurrencyPickerPopoverView(
                    currencies: selectionCurrencies(for: activeSheet),
                    selectedCurrency: selectedCurrencyOption(for: activeSheet),
                    onSelect: { currency in
                        updateSelection(for: activeSheet, currency: currency)
                        viewModel.applyFilters()
                        activeFilterSheet = nil
                    },
                    onDismiss: { activeFilterSheet = nil },
                    title: activeSheet.title,
                    headerTitle: activeSheet.headerTitle,
                    searchPlaceholder: "Search",
                    showsIcon: activeSheet == .currency,
                    headerOption: headerOption(for: activeSheet)
                )
            }
        }
        .onAppear {
            NotificationCenter.default.post(name: .hideTopBar, object: nil)
        }
        .onDisappear {
            NotificationCenter.default.post(name: .showTopBar, object: nil)
        }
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
            
            Text("Your transactions will appear here")
                .customFont(font: .robotoBold, size: .headline)
                .foregroundColor(.primaryText)
            
            Text("All your transactions will be displayed on this page as soon as you start making transactions")
                .customFont()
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
                ZStack {
                    Circle()
                        .fill(Color.white.opacity(0.08))
                        .frame(width: 34, height: 34)
                    
                    if let svg = viewModel.getTransactionTypeSVG(for: transaction.transactionType) {
                        SVGImageView(svgString: svg, size: CGSize(width: 18, height: 18))
                    } else {
                        Image(.exchangeArrowsIc)
                            .renderingMode(.template)
                            .foregroundStyle(.primaryText)
                            .frame(width: 16, height: 16)
                    }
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
                    Text(transactionAmountText(transaction))
                        .customFont(font: .robotoBold, size: .body)
                        .foregroundStyle(.primaryText)
                    
                    Text(transaction.status.capitalized)
                        .customFont(font: .robotoRegular, size: .footnote)
                        .foregroundStyle(transaction.statusColor)
                }
                
                Image(.arrowForwardIc)
                    .renderingMode(.template)
                    .foregroundStyle(.primaryText)
                    .padding(.leading, 6)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(.white.opacity(0.08))
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private func optionsForSheet(_ sheet: FilterSheetType) -> [String] {
        switch sheet {
        case .currency:
            return viewModel.currencyOptions
        case .status:
            return viewModel.statusOptions
        case .type:
            return viewModel.typeOptions
        }
    }
    
    private func bindingForSelection(_ sheet: FilterSheetType) -> Binding<String> {
        switch sheet {
        case .currency:
            return $viewModel.selectedCurrencyFilter
        case .status:
            return $viewModel.selectedStatusFilter
        case .type:
            return $viewModel.selectedTypeFilter
        }
    }
    
    private func bindingForSearch(_ sheet: FilterSheetType) -> Binding<String> {
        switch sheet {
        case .currency:
            return $currencySearchText
        case .status:
            return $statusSearchText
        case .type:
            return $typeSearchText
        }
    }
    
    private func selectionCurrencies(for sheet: FilterSheetType) -> [ExchangeCurrency] {
        optionsForSheet(sheet)
            .filter { $0 != sheet.headerTitle }
            .enumerated()
            .map { index, option in
                ExchangeCurrency(
                    id: index + 1,
                    code: option,
                    name: option,
                    symbol: option,
                    logo: "",
                    decimal: 0,
                    balance: nil,
                    balanceUsd: nil
                )
            }
    }
    
    private func headerOption(for sheet: FilterSheetType) -> ExchangeCurrency {
        ExchangeCurrency(
            id: -1,
            code: sheet.headerTitle,
            name: sheet.headerTitle,
            symbol: sheet.headerTitle,
            logo: "",
            decimal: 0,
            balance: nil,
            balanceUsd: nil
        )
    }
    
    private func selectedCurrencyOption(for sheet: FilterSheetType) -> ExchangeCurrency? {
        let selected = bindingForSelection(sheet).wrappedValue
        if selected == sheet.headerTitle {
            return headerOption(for: sheet)
        }
        return selectionCurrencies(for: sheet).first(where: { $0.code == selected })
    }
    
    private func updateSelection(for sheet: FilterSheetType, currency: ExchangeCurrency) {
        bindingForSelection(sheet).wrappedValue = currency.code
    }
    
    private func transactionAmountText(_ transaction: Transaction) -> String {
        let totalValue = transaction.total
        let sign = totalValue.hasPrefix("-") ? "-" : "+"
        let absoluteValue = totalValue.hasPrefix("-") ? String(totalValue.dropFirst()) : totalValue
        return "\(sign)\(absoluteValue.formattedDecimal())"
    }
}

private enum FilterSheetType {
    case currency
    case status
    case type
    
    var title: String {
        switch self {
        case .currency: return "Select currencies"
        case .status: return "Select status"
        case .type: return "Select type"
        }
    }
    
    var headerTitle: String {
        switch self {
        case .currency: return "All currency"
        case .status: return "All Status"
        case .type: return "All Type"
        }
    }
}

private struct FilterPillButton: View {
    let title: String
    let onTap: () -> Void
    
    var body: some View {
        Button {
            onTap()
        } label: {
            HStack(spacing: 6) {
                Text(title)
                    .customFont(font: .robotoRegular, size: .footnote)
                    .foregroundStyle(.primaryText)
                
                Image(.dropdownDownArrowIc)
                    .resizable()
                    .frame(width: 12, height: 12)
                    .foregroundStyle(.primaryText)
            }
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(.white.opacity(0.08))
            .clipShape(Capsule())
        }
        .buttonStyle(PlainButtonStyle())
    }
}

private struct FilterSelectionSheetView: View {
    let title: String
    let headerTitle: String
    let searchPlaceholder: String
    @Binding var searchText: String
    let options: [String]
    @Binding var selectedValue: String
    let onClose: () -> Void
    let onSelectionChanged: () -> Void
    
    private var filteredOptions: [String] {
        let filtered = searchText.isEmpty
            ? options
            : options.filter { $0.localizedCaseInsensitiveContains(searchText) }
        return filtered.filter { !$0.localizedCaseInsensitiveContains(headerTitle) }
    }
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.45)
                .ignoresSafeArea()
                .background(.ultraThinMaterial)
                .onTapGesture {
                    onClose()
                }
            
            VStack(spacing: 0) {
                HStack {
                    Text(title)
                        .customFont(font: .robotoBold, size: .headline)
                        .foregroundStyle(.primaryText)
                    
                    Spacer()
                    
                    Button {
                        onClose()
                    } label: {
                        Image(.closeIc)
                            .renderingMode(.template)
                            .foregroundStyle(.primaryText)
                            .frame(width: 16, height: 16)
                            .padding(8)
                            .background(Color.white.opacity(0.08))
                            .clipShape(Circle())
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                .padding(.bottom, 12)
                .background(Color.white.opacity(0.04))
                
                HStack(spacing: 10) {
                    Image(.searchIc)
                        .renderingMode(.template)
                        .foregroundStyle(.tertiaryText)
                    
                    TextField(searchPlaceholder, text: $searchText)
                        .customFont(font: .robotoRegular, size: .body)
                        .foregroundStyle(.primaryText)
                        .textInputAutocapitalization(.never)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(Color.white.opacity(0.06))
                .clipShape(Capsule())
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                
                ScrollView {
                    VStack(spacing: 0) {
                        Button {
                            selectedValue = headerTitle
                            onSelectionChanged()
                            onClose()
                        } label: {
                            HStack {
                                Text(headerTitle)
                                    .customFont(font: .robotoRegular, sizeValue: 12)
                                    .foregroundStyle(.primaryText)
                                
                                Spacer()
                                
                                if selectedValue == headerTitle {
                                    Image(systemName: "checkmark")
                                        .foregroundStyle(.primaryBlue)
                                }
                            }
                            .padding(.horizontal, 20)
                            .padding(.vertical, 12)
                            .background(Color.white.opacity(0.06))
                        }
                        .buttonStyle(PlainButtonStyle())
                        
                        Divider()
                            .background(Color.white.opacity(0.06))
                        
                        ForEach(filteredOptions, id: \.self) { option in
                            Button {
                                selectedValue = option
                                onSelectionChanged()
                                onClose()
                            } label: {
                                HStack {
                                    Text(option)
                                        .customFont(font: .robotoRegular, size: .body)
                                        .foregroundStyle(.primaryText)
                                    
                                    Spacer()
                                    
                                    if selectedValue == option {
                                        Image(systemName: "checkmark")
                                            .foregroundStyle(.primaryGreen)
                                    }
                                }
                                .padding(.horizontal, 20)
                                .padding(.vertical, 12)
                                .background(selectedValue == option ? Color.primaryBlue.opacity(0.15) : Color.clear)
                            }
                            .buttonStyle(PlainButtonStyle())
                            
                            Divider()
                                .background(Color.white.opacity(0.06))
                        }
                    }
                }
                .frame(maxHeight: 420)
            }
            .background(.primaryBackground)
            .clipShape(RoundedRectangle(cornerRadius: 18))
            .overlay(
                RoundedRectangle(cornerRadius: 18)
                    .stroke(.white.opacity(0.1), lineWidth: 1)
            )
            .padding(.horizontal, 20)
        }
    }
}

#Preview {
    TransactionsView(viewModel: TransactionsViewModel(api: MockApiManager()))
}
