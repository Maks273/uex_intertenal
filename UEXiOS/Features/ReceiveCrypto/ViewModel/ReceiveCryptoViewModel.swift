//
//  ReceiveCryptoViewModel.swift
//  UEXiOS
//
//  Created by Maks Paidych on 07.12.2025.
//

import Foundation
import Combine
import UIKit

@MainActor class ReceiveCryptoViewModel: ObservableObject {
    @Published private(set) var currentStep: Int = 1
    @Published var searchText: String = ""
    @Published private(set) var availableCryptos: [Balance] = []
    @Published private(set) var availableNetworks: [Balance] = []
    @Published private(set) var selectedCrypto: Balance?
    @Published private(set) var selectedNetwork: Balance?
    @Published private(set) var receivingAddress: String?
    @Published private(set) var isLoading: Bool = false
    @Published private(set) var isLoadingAddress: Bool = false
    @Published var errorMessage: String?
    @Published var showCopySuccessAlert: Bool = false
    
    private var addressLoadingTask: Task<Void, Never>?
    
    var title: String {
        switch currentStep {
        case 1: return "SELECT CRYPTO"
        case 2: return "SELECT NETWORK"
        case 3: return "RECEIVE CRYPTO"
        default: return ""
        }
    }
    let maxSteps: Int = 3
    private let api: APIManagerProtocol
    private let cacheManager = BalanceCacheManager.shared
    
    var filteredCryptos: [Balance] {
        if searchText.isEmpty {
            return availableCryptos
        }
        return availableCryptos.filter { balance in
            balance.currency.code.localizedCaseInsensitiveContains(searchText) ||
            balance.currency.name.localizedCaseInsensitiveContains(searchText)
        }
    }
    
    var filteredNetworks: [Balance] {
        if searchText.isEmpty {
            return availableNetworks
        }
        return availableNetworks.filter { balance in
            balance.currency.code.localizedCaseInsensitiveContains(searchText) ||
            balance.currency.name.localizedCaseInsensitiveContains(searchText)
        }
    }
    
    init(api: APIManagerProtocol) {
        self.api = api
    }
    
    func loadData() async {
        guard !isLoading else { return }
        isLoading = true
        
        do {
            var enrichedBalances: [Balance]?
            var currencies: [CurrencyDetail]?
            
            if await cacheManager.hasValidCache {
                enrichedBalances = await cacheManager.getCachedBalances()
                currencies = await cacheManager.getCachedCurrencies()
            }
            
            if enrichedBalances == nil || currencies == nil {
                let balancesTask = Task { @MainActor [api] in
                    try await api.getBalances()
                }
                
                let currenciesTask = Task { @MainActor [api] in
                    try await api.getCurrencies()
                }
                
                let balancesResponse = try await balancesTask.value
                let currenciesResponse = try await currenciesTask.value
                
                let balanceResponses = balancesResponse.data
                currencies = currenciesResponse.data
                
                if let currencies = currencies {
                    await cacheManager.cacheCurrencies(currencies)
                }
                
                guard let currencies = currencies else {
                    throw NSError(domain: "ReceiveCryptoViewModel", code: -1, userInfo: [NSLocalizedDescriptionKey: "Failed to load currencies"])
                }
                
                let currencyDict = Dictionary(uniqueKeysWithValues: currencies.map { ($0.id, $0) })
                
                var enriched: [Balance] = []
                
                for balanceResponse in balanceResponses {
                    guard let currency = currencyDict[balanceResponse.currencyId] else {
                        continue
                    }
                    
                    if currency.type == "fiat" && currency.isBase == false {
                        continue
                    }
                    
                    let enrichedCurrency = BalanceCurrency(
                        id: currency.id,
                        name: currency.name,
                        code: currency.code,
                        symbol: currency.symbol,
                        decimal: currency.decimal,
                        logo: currency.logo,
                        type: currency.type,
                        isBase: currency.isBase,
                        network: currency.network,
                        chainIcon: currency.chain?.icon,
                        chainTitle: currency.chain?.title,
                        chainShortName: currency.chain?.shortName
                    )
                    
                    let enrichedBalance = Balance(
                        id: balanceResponse.currencyId,
                        balance: balanceResponse.balance,
                        balanceUsd: balanceResponse.balanceUsd,
                        sort: balanceResponse.sort,
                        currency: enrichedCurrency,
                        address: balanceResponse.address
                    )
                    enriched.append(enrichedBalance)
                }
                
                enrichedBalances = enriched
                
                if let enrichedBalances = enrichedBalances {
                    await cacheManager.cacheBalances(enrichedBalances)
                }
            }
            
            guard let enrichedBalances = enrichedBalances else {
                throw NSError(domain: "ReceiveCryptoViewModel", code: -1, userInfo: [NSLocalizedDescriptionKey: "Failed to load data"])
            }
            
            // Get currencies for sorting - use cached or reload if needed
            var currenciesForSorting = currencies
            if currenciesForSorting == nil {
                currenciesForSorting = await cacheManager.getCachedCurrencies()
            }
            
            guard let currenciesForSorting = currenciesForSorting else {
                throw NSError(domain: "ReceiveCryptoViewModel", code: -1, userInfo: [NSLocalizedDescriptionKey: "Failed to load currencies for sorting"])
            }
            
            let currencyOrderMap = Dictionary(uniqueKeysWithValues: currenciesForSorting.enumerated().map { ($0.element.id, $0.offset) })
            
            let baseCryptoCurrencies = currenciesForSorting.filter { currency in
                currency.isBase == true && currency.type != "fiat"
            }
            
            let balancesByCode = Dictionary(grouping: enrichedBalances) { $0.currency.code }
            
            let uniqueCryptos = baseCryptoCurrencies.map { currency -> Balance in
                if let balances = balancesByCode[currency.code] {
                    if let baseBalance = balances.first(where: { $0.currency.isBase == true }) {
                        return baseBalance
                    }
                    if let firstBalance = balances.first {
                        return firstBalance
                    }
                }
                let enrichedCurrency = BalanceCurrency(
                    id: currency.id,
                    name: currency.name,
                    code: currency.code,
                    symbol: currency.symbol,
                    decimal: currency.decimal,
                    logo: currency.logo,
                    type: currency.type,
                    isBase: currency.isBase,
                    network: currency.network,
                    chainIcon: currency.chain?.icon,
                    chainTitle: currency.chain?.title,
                    chainShortName: currency.chain?.shortName
                )
                
                return Balance(
                    id: currency.id,
                    balance: "0",
                    balanceUsd: "0",
                    sort: 100,
                    currency: enrichedCurrency,
                    address: nil
                )
            }
            .sorted { balance1, balance2 in
                let order1 = currencyOrderMap[balance1.currency.id] ?? Int.max
                let order2 = currencyOrderMap[balance2.currency.id] ?? Int.max
                
                if order1 == order2 {
                    return balance1.currency.id < balance2.currency.id
                }
                return order1 < order2
            }
            
            availableCryptos = uniqueCryptos
            
            isLoading = false
        } catch {
            errorMessage = "Failed to load cryptocurrencies. Please try again."
            isLoading = false
        }
    }
    
    func selectCrypto(_ crypto: Balance) {
        // Cancel any ongoing address loading
        addressLoadingTask?.cancel()
        addressLoadingTask = nil
        
        selectedCrypto = crypto
        selectedNetwork = nil
        receivingAddress = nil
        isLoadingAddress = false
        errorMessage = nil
        
        Task {
            await loadNetworks(for: crypto)
        }
    }
    
    private func loadNetworks(for crypto: Balance) async {
        var allBalances = await cacheManager.getCachedBalances() ?? []
        
        if allBalances.isEmpty {
            do {
                let balancesResponse = try await api.getBalances()
                let currenciesResponse = try await api.getCurrencies()
                
                let balanceResponses = balancesResponse.data
                let currencies = currenciesResponse.data
                
                let currencyDict = Dictionary(uniqueKeysWithValues: currencies.map { ($0.id, $0) })
                
                var enriched: [Balance] = []
                for balanceResponse in balanceResponses {
                    guard let currency = currencyDict[balanceResponse.currencyId] else {
                        continue
                    }
                    
                    if currency.type == "fiat" && currency.isBase == false {
                        continue
                    }
                    
                    let enrichedCurrency = BalanceCurrency(
                        id: currency.id,
                        name: currency.name,
                        code: currency.code,
                        symbol: currency.symbol,
                        decimal: currency.decimal,
                        logo: currency.logo,
                        type: currency.type,
                        isBase: currency.isBase,
                        network: currency.network,
                        chainIcon: currency.chain?.icon,
                        chainTitle: currency.chain?.title,
                        chainShortName: currency.chain?.shortName
                    )
                    
                    let enrichedBalance = Balance(
                        id: balanceResponse.currencyId,
                        balance: balanceResponse.balance,
                        balanceUsd: balanceResponse.balanceUsd,
                        sort: balanceResponse.sort,
                        currency: enrichedCurrency,
                        address: balanceResponse.address
                    )
                    enriched.append(enrichedBalance)
                }
                
                allBalances = enriched
                await cacheManager.cacheBalances(enriched)
            } catch {
            }
        }
        
        let networks = allBalances.filter { balance in
            balance.currency.code == crypto.currency.code
        }
        
        availableNetworks = networks.sorted { balance1, balance2 in
            if balance1.sort != balance2.sort {
                return balance1.sort < balance2.sort
            }
            return balance1.currency.id < balance2.currency.id
        }
    }
    
    func selectNetwork(_ network: Balance) {
        // Cancel previous address loading task if any
        addressLoadingTask?.cancel()
        
        selectedNetwork = network
        errorMessage = nil
        receivingAddress = nil
        isLoadingAddress = true
        
        // Start new address loading task
        addressLoadingTask = Task {
            await getReceivingAddress(for: network)
        }
    }
    
    private func getReceivingAddress(for network: Balance) async {
        // Check if task was cancelled
        guard !Task.isCancelled else { return }
        
        // Always fetch from API to ensure we have the most up-to-date and valid address
        // The address from balance data might be stale or incorrect
        do {
            let response = try await api.getOrCreateWallet(currencyId: network.id)
            
            // Check again if task was cancelled
            guard !Task.isCancelled else { return }
            
            let address = response.data.address
            
            if address.isEmpty {
                receivingAddress = nil
            } else {
                receivingAddress = address
            }
            isLoadingAddress = false
        } catch {
            // Check if task was cancelled
            guard !Task.isCancelled else { return }
            
            // If API call fails, fall back to address from balance data if available
            if let address = network.address, !address.isEmpty {
                receivingAddress = address
            } else {
                receivingAddress = nil
            }
            isLoadingAddress = false
        }
    }
    
    func nextStep() {
        guard currentStep < maxSteps else { return }
        
        errorMessage = nil
        
        if currentStep == 1 {
            guard selectedCrypto != nil else { return }
            searchText = ""
        } else if currentStep == 2 {
            guard selectedNetwork != nil else { return }
            
            if receivingAddress == nil || receivingAddress?.isEmpty == true {
                errorMessage = "Wallet not available for this cryptocurrency. Please contact support."
                return
            }
            searchText = ""
        }
        
        currentStep += 1
    }
    
    func previousStep() {
        guard currentStep > 1 else { return }
        
        currentStep -= 1
        
        searchText = ""
        errorMessage = nil
        
        if currentStep == 1 {
            // Cancel any ongoing address loading
            addressLoadingTask?.cancel()
            addressLoadingTask = nil
            
            selectedNetwork = nil
            availableNetworks = []
            receivingAddress = nil
            isLoadingAddress = false
        } else if currentStep == 2 {
            // If we have an address, stop loading indicator
            // If we don't have an address, we might need to reload it
            if receivingAddress != nil && !receivingAddress!.isEmpty {
                isLoadingAddress = false
            } else if let network = selectedNetwork {
                // Reload address if we don't have one
                isLoadingAddress = true
                addressLoadingTask = Task {
                    await getReceivingAddress(for: network)
                }
            }
        }
    }
    
    func copyAddress() {
        guard let address = receivingAddress else { return }
        UIPasteboard.general.string = address
        showCopySuccessAlert = true
    }
}
