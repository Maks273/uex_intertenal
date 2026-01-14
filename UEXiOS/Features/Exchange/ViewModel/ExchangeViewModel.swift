//
//  ExchangeViewModel.swift
//  UEXiOS
//
//  Created by Maks Paidych on 02.12.2025.
//

import Foundation
import Combine

@MainActor class ExchangeViewModel: ObservableObject {
    // MARK: - Properties
    @Published var fromAmount: String = ""
    @Published var toAmount: String = ""
    @Published var searchText: String = ""
    @Published private(set) var currentStep: Int = 1
    @Published private(set) var availableCurrencies: [ExchangeCurrency] = []
    @Published private(set) var selectedFromCurrency: ExchangeCurrency?
    @Published private(set) var selectedToCurrency: ExchangeCurrency?
    @Published private(set) var exchangeRate: ExchangeRateResponse?
    @Published private(set) var isLoading: Bool = false
    @Published private(set) var isLoadingRate: Bool = false
    @Published var errorMessage: String?
    @Published private(set) var exchangeResult: CreateExchangeResponse?
    @Published var feeOtherCurrency: Bool = false // true = pay fee in UEXC, false = pay fee in "from" currency

    var title: String {
        switch currentStep {
        case 1: return "EXCHANGE"
        case 2: return "CONFIRM EXCHANGE"
        case 3: return "EXCHANGE COMPLETE"
        default: return ""
        }
    }
    
    let maxSteps: Int = 3
    let api: APIManagerProtocol
    
    // MARK: - Computed Properties
    var filteredCurrencies: [ExchangeCurrency] {
        if searchText.isEmpty {
            return availableCurrencies
        }
        return availableCurrencies.filter { currency in
            currency.code.localizedCaseInsensitiveContains(searchText) ||
            currency.name.localizedCaseInsensitiveContains(searchText)
        }
    }
    
    var fromCurrencyBalance: String {
        guard let currency = selectedFromCurrency else { return "0" }
        
        // Check if balance exists and is not empty
        if let balance = currency.balance, !balance.isEmpty, balance != "0", balance != "0.0", balance != "0.00" {
            return formatBalance(balance)
        }
        
        // If balance is nil or zero, return "0"
        return "0"
    }
    
    var toCurrencyBalance: String {
        guard let currency = selectedToCurrency else { return "0" }
        
        // Check if balance exists and is not empty
        if let balance = currency.balance, !balance.isEmpty, balance != "0", balance != "0.0", balance != "0.00" {
            return formatBalance(balance)
        }
        
        // If balance is nil or zero, return "0"
        return "0"
    }
    
    private func formatBalance(_ balance: String) -> String {
        // Format balance with commas for thousands separator
        if let value = Double(balance) {
            let formatter = NumberFormatter()
            formatter.numberStyle = .decimal
            formatter.maximumFractionDigits = 8
            formatter.minimumFractionDigits = 0
            return formatter.string(from: NSNumber(value: value)) ?? balance
        }
        return balance
    }
    
    var feeCurrency: ExchangeCurrency? {
        guard let fees = exchangeRate?.fees, !fees.isEmpty else { return nil }
        // Find UEXC in fees, or use first fee currency
        if let uexcFee = fees.first(where: { $0.code == "UEXC" }) {
            return availableCurrencies.first(where: { $0.code == "UEXC" })
        }
        return availableCurrencies.first(where: { $0.code == fees.first?.code })
    }
    
    var totalFee: String {
        guard let rate = exchangeRate,
              let fromCurrency = selectedFromCurrency,
              let toCurrency = selectedToCurrency else { return "0" }
        
        if feeOtherCurrency, let fees = rate.fees, !fees.isEmpty {
            // If paying in other currency (UEXC), show both currencies
            if let uexcFee = fees.first(where: { $0.code == "UEXC" }) {
                // Show both UEXC and commission in "to" currency (BTC in example)
                // Format commission to match "to" currency decimal places
                let commissionValue = Double(rate.commission) ?? 0
                let formattedCommission = String(format: "%.\(toCurrency.decimal)f", commissionValue)
                return "\(uexcFee.amount) UEXC, \(formattedCommission) \(toCurrency.code)"
            } else if let firstFee = fees.first {
                let commissionValue = Double(rate.commission) ?? 0
                let formattedCommission = String(format: "%.\(toCurrency.decimal)f", commissionValue)
                return "\(firstFee.amount) \(firstFee.code), \(formattedCommission) \(toCurrency.code)"
            }
        }
        
        // Otherwise show commission in "to" currency
        let commissionValue = Double(rate.commission) ?? 0
        let formattedCommission = String(format: "%.\(toCurrency.decimal)f", commissionValue)
        return "\(formattedCommission) \(toCurrency.code)"
    }
    
    var totalAmount: String {
        guard let fromCurrency = selectedFromCurrency else { return "0" }
        return "\(fromAmount) \(fromCurrency.code)"
    }
    
    var formattedExchangeRate: String {
        guard let rate = exchangeRate,
              let fromCurrency = selectedFromCurrency,
              let toCurrency = selectedToCurrency else {
            return ""
        }
        // Format rate to remove unnecessary trailing zeros
        if let rateValue = Double(rate.rate) {
            let formatter = NumberFormatter()
            formatter.numberStyle = .decimal
            formatter.maximumFractionDigits = 8
            formatter.minimumFractionDigits = 0
            let formattedRate = formatter.string(from: NSNumber(value: rateValue)) ?? rate.rate
            return "1 \(fromCurrency.code) = \(formattedRate) \(toCurrency.code)"
        }
        return "1 \(fromCurrency.code) = \(rate.rate) \(toCurrency.code)"
    }
    
    // MARK: - Initialization
    init(api: APIManagerProtocol) {
        self.api = api
    }
    
    // MARK: - API Methods
    func loadCurrencies() async {
        guard !isLoading else { return }
        isLoading = true
        
        do {
            // Load currencies and balances in parallel
            async let currenciesResponse = api.getExchangeCurrencies()
            async let balancesResponse = api.getBalances()
            
            let (currencies, balances) = try await (currenciesResponse, balancesResponse)
            
            // Create a dictionary of balances by currencyId for quick lookup
            let balanceMap = Dictionary(uniqueKeysWithValues: balances.data.map { ($0.currencyId, $0) })
            
            // Merge balances with currencies
            availableCurrencies = currencies.data.map { currency in
                if let balance = balanceMap[currency.id] {
                    // Create a new ExchangeCurrency with balance
                    return ExchangeCurrency(
                        id: currency.id,
                        code: currency.code,
                        name: currency.name,
                        symbol: currency.symbol,
                        logo: currency.logo,
                        decimal: currency.decimal,
                        balance: balance.balance,
                        balanceUsd: balance.balanceUsd
                    )
                } else {
                    // No balance found, return currency as is
                    return currency
                }
            }
            
            // Debug: Log balances for first few currencies
            #if DEBUG
            for currency in availableCurrencies.prefix(5) {
                print("Currency: \(currency.code), Balance: \(currency.balance ?? "nil"), BalanceUSD: \(currency.balanceUsd ?? "nil")")
            }
            #endif
            
            // Update selected currencies with balances if they exist
            if let fromCurrency = selectedFromCurrency,
               let updatedFrom = availableCurrencies.first(where: { $0.id == fromCurrency.id }) {
                selectedFromCurrency = updatedFrom
            }
            
            if let toCurrency = selectedToCurrency,
               let updatedTo = availableCurrencies.first(where: { $0.id == toCurrency.id }) {
                selectedToCurrency = updatedTo
            }
            
            // Set default currencies: USD -> BTC (only if not already selected)
            if selectedFromCurrency == nil {
                if let usd = availableCurrencies.first(where: { $0.code == "USD" }) {
                    selectedFromCurrency = usd
                }
            }
            
            if selectedToCurrency == nil {
                if let btc = availableCurrencies.first(where: { $0.code == "BTC" }) {
                    selectedToCurrency = btc
                }
            }
            
            isLoading = false
        } catch {
            errorMessage = "Failed to load currencies. Please try again."
            isLoading = false
        }
    }
    
    func selectFromCurrency(_ currency: ExchangeCurrency) {
        selectedFromCurrency = currency
        fromAmount = ""
        toAmount = ""
        exchangeRate = nil
        
        // If same currency selected for "to", clear it
        if selectedToCurrency?.id == currency.id {
            selectedToCurrency = nil
        }
    }
    
    func selectToCurrency(_ currency: ExchangeCurrency) {
        selectedToCurrency = currency
        toAmount = ""
        exchangeRate = nil
        
        // If same currency selected for "from", clear it
        if selectedFromCurrency?.id == currency.id {
            selectedFromCurrency = nil
        }
        
        // Calculate rate if from currency and amount are set
        if let fromCurrency = selectedFromCurrency, !fromAmount.isEmpty {
            Task {
                await calculateRate()
            }
        }
    }
    
    func calculateRate() async {
        guard let fromCurrency = selectedFromCurrency,
              let toCurrency = selectedToCurrency,
              !fromAmount.isEmpty,
              let amount = Double(fromAmount),
              amount > 0 else {
            exchangeRate = nil
            toAmount = ""
            return
        }
        
        isLoadingRate = true
        
        do {
            let request = ExchangeRateRequest(
                from: fromCurrency.id,
                to: toCurrency.id,
                amount: fromAmount,
                feeOtherCurrency: feeOtherCurrency
            )
            let response = try await api.getExchangeRate(request: request)
            exchangeRate = response.data
            toAmount = response.data.convert
            isLoadingRate = false
        } catch {
            errorMessage = "Failed to calculate exchange rate. Please try again."
            exchangeRate = nil
            toAmount = ""
            isLoadingRate = false
        }
    }
    
    // MARK: - Navigation Methods
    func nextStep() {
        guard currentStep < maxSteps else { return }
        
        errorMessage = nil
        
        if currentStep == 1 {
            guard selectedFromCurrency != nil,
                  selectedToCurrency != nil,
                  !fromAmount.isEmpty,
                  exchangeRate != nil else {
                errorMessage = "Please select currencies and enter amount"
                return
            }
            searchText = ""
        } else if currentStep == 2 {
            Task {
                await createExchange()
            }
            return
        }
        
        currentStep += 1
    }
    
    func previousStep() {
        guard currentStep > 1 else { return }
        currentStep -= 1
        searchText = ""
        errorMessage = nil
    }
    
    // MARK: - Exchange Methods
    private func createExchange() async {
        guard let fromCurrency = selectedFromCurrency,
              let toCurrency = selectedToCurrency,
              !fromAmount.isEmpty else {
            errorMessage = "Please fill in all required fields"
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        do {
            let request = CreateExchangeRequest(
                from: fromCurrency.id,
                to: toCurrency.id,
                amount: fromAmount,
                feeOtherCurrency: feeOtherCurrency
            )
            let response = try await api.createExchange(request: request)
            exchangeResult = response.data
            isLoading = false
            // Clear any previous errors and proceed to next step
            errorMessage = nil
            currentStep += 1
        } catch {
            print("Exchange creation error: \(error)")
            if let decodingError = error as? DecodingError {
                print("Decoding error details: \(decodingError)")
                switch decodingError {
                case .keyNotFound(let key, let context):
                    print("Missing key: \(key.stringValue) at path: \(context.codingPath)")
                case .typeMismatch(let type, let context):
                    print("Type mismatch: expected \(type) at path: \(context.codingPath)")
                case .valueNotFound(let type, let context):
                    print("Value not found: \(type) at path: \(context.codingPath)")
                case .dataCorrupted(let context):
                    print("Data corrupted at path: \(context.codingPath), error: \(context.debugDescription)")
                @unknown default:
                    print("Unknown decoding error: \(decodingError)")
                }
            }
            errorMessage = "Failed to create exchange. Please try again."
            isLoading = false
        }
    }
    
    func swapCurrencies() {
        // Only swap if both currencies are selected
        guard let from = selectedFromCurrency,
              let to = selectedToCurrency else {
            return
        }
        
        // Don't swap if currencies are the same
        guard from.id != to.id else {
            return
        }
        
        // Store current values
        let tempFrom = from
        let tempTo = to
        let tempFromAmount = fromAmount
        let tempToAmount = toAmount
        
        // Clear exchange rate first to avoid stale data
        exchangeRate = nil
        
        // Swap currencies directly (this is inside the class, so private(set) doesn't prevent this)
        selectedFromCurrency = tempTo
        selectedToCurrency = tempFrom
        
        // Swap amounts - use the calculated "to" amount as the new "from" amount
        if !tempToAmount.isEmpty {
            fromAmount = tempToAmount
        } else {
            fromAmount = ""
        }
        
        // Clear "to" amount - it will be recalculated
        toAmount = ""
        
        // Recalculate rate if we have an amount
        if !fromAmount.isEmpty {
            Task {
                await calculateRate()
            }
        }
    }
    
    func exchangeAgain() {
        currentStep = 1
        // Keep currencies selected, only clear amounts and results
        fromAmount = ""
        toAmount = ""
        exchangeRate = nil
        exchangeResult = nil
        errorMessage = nil
        feeOtherCurrency = false
        
        // If currencies were cleared, set defaults again
        if selectedFromCurrency == nil || selectedToCurrency == nil {
            if let usd = availableCurrencies.first(where: { $0.code == "USD" }) {
                selectedFromCurrency = usd
            }
            if let btc = availableCurrencies.first(where: { $0.code == "BTC" }) {
                selectedToCurrency = btc
            }
        }
    }
}
