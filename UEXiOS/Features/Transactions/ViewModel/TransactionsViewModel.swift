//
//  TransactionsViewModel.swift
//  UEXiOS
//
//  Created by Maks Paidych on 01.12.2025.
//

import Foundation
import Combine

enum TimelineTransactionInterval: String, CaseIterable {
    case overTime = "Earlier"
    case today = "Today"
    case yesterday = "Yesterday"
    case four = "Date Range"
}

enum FilterSheetType {
    case currency
    case status
    case type
    
    var title: String {
        switch self {
        case .currency: return "Select Currencies"
        case .status: return "Select Status"
        case .type: return "Select Type"
        }
    }
    
    var headerTitle: String {
        switch self {
        case .currency: return "All Currency"
        case .status: return "All Status"
        case .type: return "All Type"
        }
    }
}


@MainActor class TransactionsViewModel: ObservableObject {
    @Published var interval: TimelineTransactionInterval = .overTime
    @Published var navigateToDetails: Bool = false
    @Published private(set) var isFilterOpened: Bool = false
    @Published private(set) var loadingState: LoadingState = .idle
    @Published private(set) var transactions: [Transaction] = []
    @Published private(set) var currentPage: Int = 1
    @Published private(set) var totalCount: Int = 0
    @Published private(set) var hasNextPage: Bool = false
    @Published private(set) var lastPage: Int = 1
    @Published private(set) var isLoadingNextPage: Bool = false
    @Published private(set) var isRefreshing: Bool = false
    @Published var activeFilterSheet: FilterSheetType?
    @Published var selectedCurrency: String? = nil
    @Published var selectedStatus: String? = nil
    @Published var selectedType: String? = nil
    @Published private(set) var metadata: TransactionMetadata?
    @Published var selectedCurrencyFilter: String = ""
    @Published var selectedStatusFilter: String = "All Status"
    @Published var selectedTypeFilter: String = "All Type"
    @Published var selectedCurrencyOption: ExchangeCurrency?
    @Published var selectedStatusOption: ExchangeCurrency?
    @Published var selectedTypeOption: ExchangeCurrency?
    @Published var showDateRangePicker: Bool = false
    @Published var dateFrom: Date? = nil
    @Published var dateTo: Date? = nil
    @Published private(set) var availableCurrencies: [ExchangeCurrency] = []
    
    var selectedTransaction: Transaction?
    let perPage: Int = 10
    let api: APIManagerProtocol
    private var loadNextPageTask: Task<Void, Never>?
    private var cachedStatusOptions: [String] = ["All Status"]
    private var cachedTypeOptions: [String] = ["All Type"]
    private var loadTask: Task<Void, Never>?
    private var refreshTask: Task<Void, Never>?
    private var lastFailedPage: Int?
    private var lastFailedPageTime: Date?
    private var cancellables = Set<AnyCancellable>()
    
    init(api: APIManagerProtocol) {
        self.api = api
        selectedCurrencyOption = headerCurrencyOption
        selectedStatusOption = headerStatusOption
        selectedTypeOption = headerTypeOption

//        $selectedCurrencyOption
//            .compactMap { $0 }
//            .removeDuplicates(by: { $0.code == $1.code })
//            .dropFirst()
//            .sink { [weak self] currency in
//                self?.applyCurrencyFilter(currency)
//                self?.activeFilterSheet = nil
//            }
//            .store(in: &cancellables)

        $selectedStatusOption
            .compactMap { $0 }
            .removeDuplicates(by: { $0.code == $1.code })
            .dropFirst()
            .sink { [weak self] status in
                self?.applyStatusFilter(status)
                self?.activeFilterSheet = nil
            }
            .store(in: &cancellables)

        $selectedTypeOption
            .compactMap { $0 }
            .removeDuplicates(by: { $0.code == $1.code })
            .dropFirst()
            .sink { [weak self] type in
                self?.applyTypeFilter(type)
                self?.activeFilterSheet = nil
            }
            .store(in: &cancellables)
    }

    deinit {
        loadNextPageTask?.cancel()
        loadTask?.cancel()
        refreshTask?.cancel()
    }
    
    func loadMetadata() async {
        do {
            let response = try await api.getTransactionsMetadata()
            metadata = response.data
            if let statuses = response.data.statuses {
                cachedStatusOptions = ["All Status"] + statuses.values.sorted()
            }
            if let types = response.data.type {
                cachedTypeOptions = ["All Type"] + types.values.sorted()
            }
        } catch {
            print("Error loading metadata: \(error)")
        }
    }

    func loadCurrencies() async {
        do {
            let response = try await api.getCurrencies()
            availableCurrencies = response.data
                .filter( { $0.isBase == true })
                .map {
                    ExchangeCurrency(
                        id: $0.id,
                        code: $0.code,
                        name: $0.name,
                        symbol: $0.symbol,
                        logo: $0.logo,
                        decimal: $0.decimal,
                        balance: nil,
                        balanceUsd: nil
                    )
                }
                .sorted { $0.code.localizedCaseInsensitiveCompare($1.code) == .orderedAscending }
        } catch {
            print("Error loading currencies: \(error)")
        }
    }

    var headerCurrencyOption: ExchangeCurrency {
        ExchangeCurrency(
            id: -1,
            code: "All currency",
            name: "All currency",
            symbol: "All currency",
            logo: "",
            decimal: 0,
            balance: nil,
            balanceUsd: nil
        )
    }

    private var currentCurrencyOption: ExchangeCurrency {
        if selectedCurrencyFilter == headerCurrencyOption.code {
            return headerCurrencyOption
        }
        return availableCurrencies.first(where: { $0.code == selectedCurrencyFilter }) ?? headerCurrencyOption
    }

    var headerStatusOption: ExchangeCurrency {
        ExchangeCurrency(
            id: -1,
            code: "All Status",
            name: "All Status",
            symbol: "All Status",
            logo: "",
            decimal: 0,
            balance: nil,
            balanceUsd: nil
        )
    }

    var headerTypeOption: ExchangeCurrency {
        ExchangeCurrency(
            id: -1,
            code: "All Type",
            name: "All Type",
            symbol: "All Type",
            logo: "",
            decimal: 0,
            balance: nil,
            balanceUsd: nil
        )
    }

    var statusPickerOptions: [ExchangeCurrency] {
        statusOptions
            .filter { $0 != headerStatusOption.code }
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

    var typePickerOptions: [ExchangeCurrency] {
        typeOptions
            .filter { $0 != headerTypeOption.code }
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

    private var currentStatusOption: ExchangeCurrency {
        if selectedStatusFilter == headerStatusOption.code {
            return headerStatusOption
        }
        return statusPickerOptions.first(where: { $0.code == selectedStatusFilter }) ?? headerStatusOption
    }

    private var currentTypeOption: ExchangeCurrency {
        if selectedTypeFilter == headerTypeOption.code {
            return headerTypeOption
        }
        return typePickerOptions.first(where: { $0.code == selectedTypeFilter }) ?? headerTypeOption
    }

    func applyCurrencyFilter(_ currency: ExchangeCurrency) {
        selectedCurrencyFilter = currency.code
        applyFilters()
    }

    func applyStatusFilter(_ status: ExchangeCurrency) {
        selectedStatusFilter = status.code
        applyFilters()
    }

    func applyTypeFilter(_ type: ExchangeCurrency) {
        selectedTypeFilter = type.code
        applyFilters()
    }

    func handleIntervalSelection(_ option: TimelineTransactionInterval) {
        if option == .four {
            showDateRangePicker = true
            return
        }
        dateFrom = nil
        dateTo = nil
        interval = option
        Task {
            await refreshTransactions()
        }
    }

    func openFilterSheet(_ sheet: FilterSheetType) async {
        switch sheet {
        case .currency:
            if availableCurrencies.isEmpty {
                await loadCurrencies()
            }
            selectedCurrencyOption = currentCurrencyOption
        case .status, .type:
            if metadata == nil {
                await loadMetadata()
            }
            if sheet == .status {
                selectedStatusOption = currentStatusOption
            } else {
                selectedTypeOption = currentTypeOption
            }
        }
        activeFilterSheet = sheet
    }

    func selectTransaction(_ transaction: Transaction) {
        selectedTransaction = transaction
        navigateToDetails = true
    }

    func loadInitialDataIfNeeded() async {
        let needsMetadata = metadata == nil
        let needsTransactions = transactions.isEmpty
        let needsCurrencies = availableCurrencies.isEmpty

        async let metadataTask: Void = {
            if needsMetadata {
                await loadMetadata()
            }
        }()

        async let transactionsTask: Void = {
            if needsTransactions {
                await loadTransactions()
            }
        }()

        async let currenciesTask: Void = {
            if needsCurrencies {
                await loadCurrencies()
            }
        }()

        await metadataTask
        await transactionsTask
        await currenciesTask
    }
    
    func loadTransactions(append: Bool = false) async {
        if !append {
//            loadTask?.cancel()
//            loadNextPageTask?.cancel()
            isLoadingNextPage = false
        } else if isLoadingNextPage {
            return
        }

        if append {
            isLoadingNextPage = true
        } else {
            guard loadingState != .loading else { return }
            loadingState = .loading
        }
        
        do {
            let (dateFrom, dateTo) = getDateRange()
            let response = try await api.getTransactions(
                page: currentPage,
                perPage: perPage,
                dateFrom: dateFrom,
                dateTo: dateTo,
                currency: selectedCurrency,
                status: selectedStatus,
                type: selectedType,
                paymentMethod: nil
            )
            
            if append {
                let newTransactions = response.data.data
                let existingIds = Set(transactions.map { $0.id })
                let uniqueNewTransactions = newTransactions.filter { !existingIds.contains($0.id) }
                transactions.append(contentsOf: uniqueNewTransactions)
            } else {
                transactions = response.data.data
            }
            
            totalCount = response.data.total
            hasNextPage = response.data.hasNextPage
            lastPage = response.data.lastPage
            if append {
                isLoadingNextPage = false
            } else {
                loadingState = .success
            }
            lastFailedPage = nil
            lastFailedPageTime = nil
        } catch {
            print("Error loading transactions: \(error)")
            if append {
                isLoadingNextPage = false
                if currentPage > 1 {
                    currentPage -= 1
                }
                lastFailedPage = currentPage + 1
                lastFailedPageTime = Date()
            } else {
                loadingState = .failure
            }
        }
    }
    
    func loadNextPage() async {
        guard !isLoadingNextPage,
              !isRefreshing,
              loadingState != .loading,
              hasNextPage,
              currentPage < lastPage else { return }
        if let failedPage = lastFailedPage,
           failedPage == currentPage + 1,
           let failedAt = lastFailedPageTime,
           Date().timeIntervalSince(failedAt) < 2 {
            return
        }
//        loadNextPageTask?.cancel()
        loadNextPageTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 200_000_000)
            guard let self, !Task.isCancelled else { return }
            guard self.hasNextPage && !self.isLoadingNextPage else { return }
            self.currentPage += 1
            await self.loadTransactions(append: true)
        }
    }
    
    func setSelectedCurrency(_ currency: ExchangeCurrency) {
        activeFilterSheet = nil
        selectedCurrencyOption = currency
        applyCurrencyFilter(currency)
    }
    
    func goToPage(_ page: Int) async {
        guard page >= 1 && page <= lastPage && page != currentPage && loadingState != .loading else { return }
        currentPage = page
        transactions = [] // Clear current transactions
        await loadTransactions()
    }
    
    func refreshTransactions() async {
//        loadNextPageTask?.cancel()
//        loadTask?.cancel()
//        refreshTask?.cancel()
        isLoadingNextPage = false
        isRefreshing = true
        currentPage = 1
        lastFailedPage = nil
        lastFailedPageTime = nil

        refreshTask = Task { [weak self] in
            guard let self else { return }
            async let metadataTask: Void = self.loadMetadata()
            async let transactionsTask: Void = self.loadTransactions()
            async let currenciesTask: Void = self.loadCurrencies()
            _ = await (metadataTask, transactionsTask, currenciesTask)
            if !Task.isCancelled {
                self.isRefreshing = false
            }
        }

        await refreshTask?.value
    }
    
    func applyDateRange() {
        interval = .four
        Task {
            await refreshTransactions()
        }
    }
    
    func toggleFilter() {
        if isFilterOpened {
            selectedCurrencyOption = headerCurrencyOption
            selectedStatusOption = headerStatusOption
            selectedTypeOption = headerTypeOption
        }
        isFilterOpened.toggle()
        if isFilterOpened && metadata == nil {
            Task {
                await loadMetadata()
            }
        }
    }
    
    func applyFilters() {
//        loadTask?.cancel()
//        loadNextPageTask?.cancel()
//        refreshTask?.cancel()
        currentPage = 1
        lastFailedPage = nil
        lastFailedPageTime = nil
        transactions = []
        isLoadingNextPage = false
        loadingState = .idle
        
        // Convert filter selections to API parameters
        selectedCurrency = selectedCurrencyFilter == "All currency" ? nil : selectedCurrencyFilter
        
        // Map status display name to API key
        if selectedStatusFilter == "All Status" {
            selectedStatus = nil
        } else if let statuses = metadata?.statuses {
            selectedStatus = statuses.first(where: { $0.value == selectedStatusFilter })?.key
        }
        
        // Map type display name to API key
        if selectedTypeFilter == "All Type" {
            selectedType = nil
        } else if let types = metadata?.type {
            selectedType = types.first(where: { $0.value == selectedTypeFilter })?.key
        }
        
        loadTask = Task { [weak self] in
            await self?.loadTransactions()
        }
    }
    
    private func getDateRange() -> (String?, String?) {
        let calendar = Calendar.current
        let now = Date()
        
        switch interval {
        case .overTime:
            return (nil, nil)
        case .today:
            let startOfDay = calendar.startOfDay(for: now)
            let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay)!
            return (formatDate(startOfDay), formatDate(startOfDay))
        case .yesterday:
            let yesterday = calendar.date(byAdding: .day, value: -1, to: now)!
            let startOfDay = calendar.startOfDay(for: yesterday)
            let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay)!
            return (formatDate(startOfDay), formatDate(startOfDay))
        case .four:
            // Date range - use selected dates
            if let from = dateFrom, let to = dateTo {
                return (formatDate(from), formatDate(to))
            }
            return (nil, nil)
        }
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.locale = Locale(identifier: "en_US_POSIX")
        return formatter.string(from: date)
    }
    
    // Filter options for UI
    var statusOptions: [String] {
        if let statuses = metadata?.statuses {
            return ["All Status"] + statuses.values.sorted()
        }
        return cachedStatusOptions
    }
    
    var typeOptions: [String] {
        if let types = metadata?.type {
            return ["All Type"] + types.values.sorted()
        }
        return cachedTypeOptions
    }
    
    // Get SVG image for transaction type
    func getTransactionTypeSVG(for transactionType: TransactionType) -> String? {
        return transactionType.getSVGImage(metadata: metadata)
    }


    func transactionAmountText(_ transaction: Transaction) -> String {
        let totalValue = transaction.total
        let sign = totalValue.hasPrefix("-") ? "-" : "+"
        let absoluteValue = totalValue.hasPrefix("-") ? String(totalValue.dropFirst()) : totalValue
        let formattedAmount = formatTransactionAmount(
            absoluteValue,
            precision: transaction.currency.decimal
        )
        return "\(sign)\(formattedAmount)"
    }

    private func formatTransactionAmount(_ value: String, precision: Int) -> String {
        let sanitized = value
            .replacingOccurrences(of: ",", with: "")
            .replacingOccurrences(of: " ", with: "")
        
        if let dotIndex = sanitized.firstIndex(of: ".") {
            let fractional = sanitized[sanitized.index(after: dotIndex)...]
            if fractional.allSatisfy({ $0 == "0" }) {
                let integerPart = String(sanitized[..<dotIndex])
                let normalized = integerPart.isEmpty ? "0" : integerPart
                return normalized.formattedDecimal(precision: 0, usesGroupingSeparator: true)
            }
        }
        
        if sanitized == "0" {
            return "0".formattedDecimal(precision: 0, usesGroupingSeparator: true)
        }
        
        return sanitized.formattedDecimal(
            precision: precision,
            usesGroupingSeparator: true
        )
    }
}
