//
//  ReceiveCryptoViewModel.swift
//  UEXiOS
//
//  Created by Maks Paidych on 07.12.2025.
//

import Foundation
import Combine

@MainActor class ReceiveCryptoViewModel: ObservableObject {
    @Published private(set) var currentStep: Int = 1
    @Published var searchText: String = ""
    @Published private(set) var availableCryptos: [Balance] = []
    @Published private(set) var availableNetworks: [Balance] = []
    @Published private(set) var selectedCrypto: Balance?
    @Published private(set) var selectedNetwork: Balance?
    @Published private(set) var receivingAddress: String?
    @Published private(set) var isLoading: Bool = false
    @Published var errorMessage: String?
    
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
        errorMessage = nil
        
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
                    print("ReceiveCryptoViewModel: Sample currencies with isBase:")
                    for currency in currencies.prefix(20) {
                        let isBaseValue = currency.isBase ?? false
                        let isBaseString = currency.isBase == nil ? "nil" : (isBaseValue ? "true" : "false")
                        print("  - \(currency.code) (id: \(currency.id), type: \(currency.type ?? "nil")): isBase = \(isBaseString), network = \(currency.network)")
                    }
                    await cacheManager.cacheCurrencies(currencies)
                }
                
                guard let currencies = currencies else {
                    throw NSError(domain: "ReceiveCryptoViewModel", code: -1, userInfo: [NSLocalizedDescriptionKey: "Failed to load currencies"])
                }
                
                let currencyDict = Dictionary(uniqueKeysWithValues: currencies.map { ($0.id, $0) })
                
                var enriched: [Balance] = []
                print("ReceiveCryptoViewModel: Processing \(balanceResponses.count) balance responses")
                print("ReceiveCryptoViewModel: Available currencies: \(currencies.count)")
                
                for balanceResponse in balanceResponses {
                    guard let currency = currencyDict[balanceResponse.currencyId] else {
                        print("ReceiveCryptoViewModel: Currency not found for currency_id: \(balanceResponse.currencyId)")
                        continue
                    }
                    
                    print("ReceiveCryptoViewModel: Processing balance for currency_id: \(balanceResponse.currencyId), code: \(currency.code), type: \(currency.type ?? "nil"), isBase: \(currency.isBase ?? false)")
                    
                    if currency.type == "fiat" && currency.isBase == false {
                        print("ReceiveCryptoViewModel: Skipping fiat with isBase=false: \(currency.code)")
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
                        chainIcon: currency.chain?.icon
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
                    print("ReceiveCryptoViewModel: Added enriched balance for \(currency.code)")
                }
                
                print("ReceiveCryptoViewModel: Total enriched balances: \(enriched.count)")
                enrichedBalances = enriched
                
                if let enrichedBalances = enrichedBalances {
                    await cacheManager.cacheBalances(enrichedBalances)
                }
            }
            
            guard let enrichedBalances = enrichedBalances else {
                throw NSError(domain: "ReceiveCryptoViewModel", code: -1, userInfo: [NSLocalizedDescriptionKey: "Failed to load data"])
            }
            
            let uniqueCryptos = Dictionary(grouping: enrichedBalances) { $0.currency.code }
                .compactMap { (code, balances) -> Balance? in
                    return balances.first { balance in
                        (balance.currency.isBase == true) && (balance.currency.type != "fiat")
                    }
                }
                .sorted { $0.sort < $1.sort }
            
            print("ReceiveCryptoViewModel: Found \(uniqueCryptos.count) unique cryptos")
            print("ReceiveCryptoViewModel: Crypto codes: \(uniqueCryptos.map { $0.currency.code })")
            
            availableCryptos = uniqueCryptos
            
            isLoading = false
        } catch {
            print("Error loading balances: \(error)")
            errorMessage = "Failed to load cryptocurrencies. Please try again."
            isLoading = false
        }
    }
    
    func selectCrypto(_ crypto: Balance) {
        selectedCrypto = crypto
        
        Task {
            await loadNetworks(for: crypto)
        }
    }
    
    private func loadNetworks(for crypto: Balance) async {
        let allBalances = await cacheManager.getCachedBalances() ?? []
        
        let networks = allBalances.filter { balance in
            balance.currency.code == crypto.currency.code
        }
        
        print("ReceiveCryptoViewModel: Loading networks for \(crypto.currency.code)")
        print("ReceiveCryptoViewModel: Found \(networks.count) networks:")
        for network in networks {
            print("  - \(network.currency.code) on \(network.currency.network) (id: \(network.id))")
        }
        
        availableNetworks = networks.sorted { $0.sort < $1.sort }
    }
    
    func selectNetwork(_ network: Balance) {
        selectedNetwork = network
        
        Task {
            await getReceivingAddress(for: network)
        }
    }
    
    private func getReceivingAddress(for network: Balance) async {
        if let address = network.address, !address.isEmpty {
            receivingAddress = address
            return
        }
        
        do {
            let response = try await api.getOrCreateWallet(currencyId: network.id)
            receivingAddress = response.data.address
        } catch {
            print("Error getting wallet address: \(error)")
            errorMessage = "Failed to get receiving address. Please try again."
        }
    }
    
    func nextStep() {
        guard currentStep < maxSteps else { return }
        
        if currentStep == 1 {
            guard selectedCrypto != nil else { return }
        } else if currentStep == 2 {

            guard selectedNetwork != nil, receivingAddress != nil else { return }
        }
        
        currentStep += 1
    }
    
    func previousStep() {
        guard currentStep > 1 else { return }
        currentStep -= 1
        
        if currentStep == 1 {

            selectedNetwork = nil
            availableNetworks = []
            receivingAddress = nil
        }
    }
}
