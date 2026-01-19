//
//  TransactionsViewModel.swift
//  UEXiOS
//
//  Created by Maks Paidych on 01.12.2025.
//

import Foundation
import Combine

enum TimelineTransactionInterval: String, CaseIterable {
    case overTime = "Over time"
    case today = "Today"
    case yesterday = "Yesterday"
    case four = "Date range"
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
    @Published var selectedCurrency: String? = nil
    @Published var selectedStatus: String? = nil
    @Published var selectedType: String? = nil
    @Published private(set) var metadata: TransactionMetadata?
    @Published var selectedCurrencyFilter: String = "All currency"
    @Published var selectedStatusFilter: String = "All Status"
    @Published var selectedTypeFilter: String = "All Type"
    @Published var showDateRangePicker: Bool = false
    @Published var dateFrom: Date? = nil
    @Published var dateTo: Date? = nil
    
    var selectedTransaction: Transaction?
    let perPage: Int = 10
    let api: APIManagerProtocol
    private var loadNextPageTask: Task<Void, Never>?
    private var cachedCurrencyOptions: [String] = ["All currency"]
    private var cachedStatusOptions: [String] = ["All Status"]
    private var cachedTypeOptions: [String] = ["All Type"]
    
    init(api: APIManagerProtocol) {
        self.api = api
    }

    deinit {
        loadNextPageTask?.cancel()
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
    
    func loadTransactions(append: Bool = false) async {
        guard loadingState != .loading else { return }
        loadingState = .loading
        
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
                transactions.append(contentsOf: response.data.data)
            } else {
                transactions = response.data.data
            }
            
            if !transactions.isEmpty {
                let uniqueCurrencies = Set(transactions.map { $0.currency.code })
                cachedCurrencyOptions = ["All currency"] + uniqueCurrencies.sorted()
            }
            
            totalCount = response.data.total
            hasNextPage = response.data.hasNextPage
            lastPage = response.data.lastPage
            loadingState = .success
        } catch {
            print("Error loading transactions: \(error)")
            loadingState = .failure
        }
    }
    
    func loadNextPage() async {
        guard hasNextPage && loadingState != .loading else { return }
        loadNextPageTask?.cancel()
        loadNextPageTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 300_000_000)
            guard let self, !Task.isCancelled else { return }
            guard self.hasNextPage && self.loadingState != .loading else { return }
            self.currentPage += 1
            await self.loadTransactions(append: true)
        }
    }
    
    func goToPage(_ page: Int) async {
        guard page >= 1 && page <= lastPage && page != currentPage && loadingState != .loading else { return }
        currentPage = page
        transactions = [] // Clear current transactions
        await loadTransactions()
    }
    
    func refreshTransactions() async {
        currentPage = 1
        transactions = []
        await loadTransactions()
    }
    
    func applyDateRange() {
        interval = .four
        Task {
            await refreshTransactions()
        }
    }
    
    func toggleFilter() {
        if isFilterOpened {
            // When closing filter, reset to default values and reload
            selectedCurrencyFilter = "All currency"
            selectedStatusFilter = "All Status"
            selectedTypeFilter = "All Type"
            applyFilters()
        }
        isFilterOpened.toggle()
        if isFilterOpened && metadata == nil {
            Task {
                await loadMetadata()
            }
        }
    }
    
    func applyFilters() {
        // Reset to first page when filters change
        currentPage = 1
        transactions = []
        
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
        
        Task {
            await loadTransactions()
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
            return (formatDate(startOfDay), formatDate(endOfDay))
        case .yesterday:
            let yesterday = calendar.date(byAdding: .day, value: -1, to: now)!
            let startOfDay = calendar.startOfDay(for: yesterday)
            let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay)!
            return (formatDate(startOfDay), formatDate(endOfDay))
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
    var currencyOptions: [String] {
        if transactions.isEmpty {
            return cachedCurrencyOptions
        }
        
        let uniqueCurrencies = Set(transactions.map { $0.currency.code })
        return ["All currency"] + uniqueCurrencies.sorted()
    }
    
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
}
