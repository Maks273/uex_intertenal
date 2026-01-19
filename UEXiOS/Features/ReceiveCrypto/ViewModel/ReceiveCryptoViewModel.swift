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
        // Ensure networks belong to selected crypto
        guard let selectedCrypto = selectedCrypto else { return [] }
        
        let networksForCrypto = availableNetworks.filter { balance in
            balance.currency.code == selectedCrypto.currency.code
        }
        
        if searchText.isEmpty {
            return networksForCrypto
        }
        return networksForCrypto.filter { balance in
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
            
            // Filter balances where currency.isBase == true (base currencies only)
            let baseBalances = enrichedBalances.filter { $0.currency.isBase == true && $0.currency.type != "fiat" }
            
            // Get unique currencies maintaining the order from balances response
            var seenCurrencyIds = Set<Int>()
            var uniqueCryptos: [Balance] = []
            
            for balance in baseBalances {
                if !seenCurrencyIds.contains(balance.currency.id) {
                    seenCurrencyIds.insert(balance.currency.id)
                    uniqueCryptos.append(balance)
                }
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
        var currencies = await cacheManager.getCachedCurrencies() ?? []
        
        if currencies.isEmpty {
            do {
                let currenciesResponse = try await api.getCurrencies()
                currencies = currenciesResponse.data
                await cacheManager.cacheCurrencies(currencies)
            } catch {
                let allBalances = await cacheManager.getCachedBalances() ?? []
                let networks = allBalances.filter { balance in
                    balance.currency.code == crypto.currency.code
                }
                availableNetworks = networks.sorted { balance1, balance2 in
                    if balance1.sort != balance2.sort {
                        return balance1.sort < balance2.sort
                    }
                    return balance1.currency.id < balance2.currency.id
                }
                return
            }
        }
        
        let allBalances = await cacheManager.getCachedBalances() ?? []
        let balanceDict = Dictionary(uniqueKeysWithValues: allBalances.map { ($0.currency.id, $0) })
        
        let matchingCurrencies = currencies.filter { currency in
            currency.code == crypto.currency.code && currency.type != "fiat"
        }
        
        var networks: [Balance] = []
        for currency in matchingCurrencies {
            if let existingBalance = balanceDict[currency.id] {
                networks.append(existingBalance)
            } else {
                let balanceCurrency = BalanceCurrency(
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
                
                let balance = Balance(
                    id: currency.id,
                    balance: "0.00000000",
                    balanceUsd: "0.00000000",
                    sort: 100, // Default sort value
                    currency: balanceCurrency,
                    address: nil
                )
                networks.append(balance)
            }
        }
        
        availableNetworks = networks.sorted { balance1, balance2 in
            if let balance1Existing = balanceDict[balance1.currency.id],
               let balance2Existing = balanceDict[balance2.currency.id] {
                if balance1Existing.sort != balance2Existing.sort {
                    return balance1Existing.sort < balance2Existing.sort
                }
            }
            return balance1.currency.id < balance2.currency.id
        }
    }
    
    func selectNetwork(_ network: Balance) {
        guard let selectedCrypto = selectedCrypto else { return }
        guard network.currency.code == selectedCrypto.currency.code else { return }
        
        addressLoadingTask?.cancel()
        
        selectedNetwork = network
        errorMessage = nil
        receivingAddress = nil
        isLoadingAddress = true
        
        addressLoadingTask = Task {
            await getReceivingAddress(for: network)
        }
    }
    
    private func getReceivingAddress(for network: Balance) async {
        guard !Task.isCancelled else { return }
        
        if let existingAddress = network.address, !existingAddress.isEmpty {
            receivingAddress = existingAddress
            errorMessage = nil
            isLoadingAddress = false
            return
        }
        
        do {
            let response = try await api.getOrCreateWallet(currencyId: network.id)
            
            guard !Task.isCancelled else { return }
            
            let address = response.data.address
            
            if address.isEmpty {
                receivingAddress = nil
                errorMessage = "Failed to create wallet address. Please try again later."
            } else {
                receivingAddress = address
                errorMessage = nil
            }
            isLoadingAddress = false
        } catch {
            guard !Task.isCancelled else { return }
            
            errorMessage = "Failed to create wallet address. Please try again later."
            receivingAddress = nil
            isLoadingAddress = false
        }
    }
    
    func nextStep() {
        guard currentStep < maxSteps else { return }
        
        if currentStep == 1 {
            guard selectedCrypto != nil else { return }
            errorMessage = nil
            searchText = ""
        } else if currentStep == 2 {
            guard selectedNetwork != nil else { return }
            
            errorMessage = nil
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
            if receivingAddress != nil && !receivingAddress!.isEmpty {
                isLoadingAddress = false
            } else if let network = selectedNetwork {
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

#if DEBUG
extension ReceiveCryptoViewModel {
    static func previewStep3() -> ReceiveCryptoViewModel {
        let viewModel = ReceiveCryptoViewModel(api: MockApiManager())
        let currency = BalanceCurrency(
            id: 1,
            name: "Tether USD",
            code: "USDT",
            symbol: "USDT",
            decimal: 6,
            logo: "1736185732.png",
            type: "crypto",
            isBase: true,
            network: "TRX",
            chainIcon: nil,
            chainTitle: "Tron",
            chainShortName: "TRX"
        )
        let network = Balance(
            id: 1,
            balance: "0.00000000",
            balanceUsd: "0.00000000",
            sort: 1,
            currency: currency,
            address: "addr1qy2pw6rgzxn4uyp6tzlz3c7480359fpcnm7fkus98lsvdlaqw4p5zjtfndqg"
        )
        
        viewModel.availableCryptos = [network]
        viewModel.availableNetworks = [network]
        viewModel.selectedCrypto = network
        viewModel.selectedNetwork = network
        viewModel.receivingAddress = network.address
        viewModel.currentStep = 3
        viewModel.isLoading = false
        viewModel.isLoadingAddress = false
        
        return viewModel
    }
}
#endif
