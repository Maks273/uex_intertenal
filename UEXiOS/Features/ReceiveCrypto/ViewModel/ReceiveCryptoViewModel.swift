//
//  ReceiveCryptoViewModel.swift
//  UEXiOS
//
//  Created by Maks Paidych on 07.12.2025.
//

import Foundation
import Combine
import UIKit

@MainActor class ReceiveCryptoViewModel: ObservableObject, LoadableViewModel {
    @Published private(set) var currentStep: Int = 1
    @Published var searchText: String = ""
    @Published private(set) var availableCryptos: [Balance] = []
    @Published private(set) var availableNetworks: [Balance] = []
    @Published var selectedCrypto: Balance?
    @Published var selectedNetwork: Balance?
    @Published private(set) var receivingAddress: String?
    @Published private(set) var loadingState: LoadingState = .idle
    @Published private(set) var isLoadingAddress: Bool = false
    
    @Published var errorMessage: String? {
        didSet {
            if let errorMessage = errorMessage, !errorMessage.isEmpty {
                ToastManager.shared.show(type: .error, message: errorMessage)
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    self.errorMessage = nil
                }
            }
        }
    }
    
    private var addressLoadingTask: Task<Void, Never>?
    
    let maxSteps: Int = 3
    private let api: APIManagerProtocol
    private let balancesRepository: BalancesRepository
    private let cacheManager = BalanceCacheManager.shared
    private var cancellables = Set<AnyCancellable>()
    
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
    
    init(api: APIManagerProtocol, preselectedBalance: Balance? = nil) {
        self.api = api
        self.balancesRepository = BalancesRepository(api: api)
        
        $selectedCrypto
            .removeDuplicates(by: { $0?.id == $1?.id })
            .sink { [weak self] crypto in
                guard let self else { return }
                guard let crypto else { return }
                self.handleSelectedCrypto(crypto)
            }
            .store(in: &cancellables)
        
        $selectedNetwork
            .removeDuplicates(by: { $0?.id == $1?.id })
            .sink { [weak self] network in
                guard let self else { return }
                guard let network else { return }
                self.handleSelectedNetwork(network)
            }
            .store(in: &cancellables)

        if let balance = preselectedBalance {
            selectedCrypto = balance
            currentStep = 2
        }
    }

    deinit {
        addressLoadingTask?.cancel()
    }
    
    func loadData() async {
        guard loadingState != .loading else { return }
        loadingState = .loading
        
        do {
            let enrichedBalances = await balancesRepository.loadEnrichedBalances()
            guard let enrichedBalances else {
                throw NSError(domain: "ReceiveCryptoViewModel", code: -1, userInfo: [NSLocalizedDescriptionKey: "Failed to load data"])
            }
            
            // Prefer base currencies; fallback to any non-fiat if base flags are missing. Exclude fiat and metals/commodities (Receive is for crypto only).
            let cryptoOnlyTypes = ["metal", "commodities"]
            let nonFiatBalances = enrichedBalances.filter { balance in
                let t = (balance.currency.type ?? "").lowercased()
                return t != "fiat" && !cryptoOnlyTypes.contains(t)
            }
            let nonUexCoins = nonFiatBalances.filter { $0.currency.code.lowercased() != "uexc" && $0.currency.code.lowercased() != "$uex" }
            let baseBalances = nonUexCoins.filter { $0.currency.isBase == true }
            let sourceBalances = baseBalances.isEmpty ? nonFiatBalances : baseBalances
            
            // Get unique currencies maintaining the order from balances response
            var seenCurrencyIds = Set<Int>()
            var uniqueCryptos: [Balance] = []
            
            for balance in sourceBalances {
                if !seenCurrencyIds.contains(balance.currency.id) {
                    seenCurrencyIds.insert(balance.currency.id)
                    uniqueCryptos.append(balance)
                }
            }
            
            availableCryptos = uniqueCryptos
            
            loadingState = .success
        } catch is CancellationError {
            loadingState = .idle
            return
        } catch let urlError as URLError where urlError.code == .cancelled {
            loadingState = .idle
            return
        } catch let apiError as APIError where apiError.statusCode == 401 {
            loadingState = .idle
            return
        } catch {
            ToastManager.shared.show(type: .error, message: "Failed to load cryptocurrencies. Please try again.")
            loadingState = .failure
        }
    }
    
    func load() async {
        await loadData()
    }
    
    func selectCrypto(_ crypto: Balance) {
        selectedCrypto = crypto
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
                    address: nil,
                    hash: nil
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
        selectedNetwork = network
    }

    private func handleSelectedCrypto(_ crypto: Balance) {
        addressLoadingTask?.cancel()
        addressLoadingTask = nil
        
        selectedNetwork = nil
        receivingAddress = nil
        isLoadingAddress = false
        searchText = ""
        
        Task {
            await loadNetworks(for: crypto)
        }
    }
    
    private func handleSelectedNetwork(_ network: Balance) {
        guard let selectedCrypto = selectedCrypto else { return }
        guard network.currency.code == selectedCrypto.currency.code else { return }
        
        addressLoadingTask?.cancel()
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
            isLoadingAddress = false
            return
        }
        
        do {
            let response = try await api.getOrCreateWallet(currencyId: network.id)
            
            guard !Task.isCancelled else { return }
            
            let address = response.data.address
            
            if address.isEmpty {
                receivingAddress = nil
                ToastManager.shared.show(type: .error, message: "Failed to create wallet address. Please try again later.")
            } else {
                receivingAddress = address
            }
            isLoadingAddress = false
        } catch {
            guard !Task.isCancelled else { return }
            
            ToastManager.shared.show(type: .error, message: "Failed to create wallet address. Please try again later.")
            receivingAddress = nil
            isLoadingAddress = false
        }
    }
    
    func nextStep() {
        guard currentStep < maxSteps else { return }
        searchText = ""
        if currentStep == 1 {
            guard selectedCrypto != nil else { return }
        } else if currentStep == 2 {
            guard selectedNetwork != nil else { return }
        }
        
        currentStep += 1
    }
    
    func previousStep() {
        guard currentStep > 1 else { return }
        
        currentStep -= 1
        
        searchText = ""
        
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
        ToastManager.shared.show(type: .success, message: "Address copied to clipboard")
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
            address: "addr1qy2pw6rgzxn4uyp6tzlz3c7480359fpcnm7fkus98lsvdlaqw4p5zjtfndqg",
            hash: nil
        )
        
        viewModel.availableCryptos = [network]
        viewModel.availableNetworks = [network]
        viewModel.selectedCrypto = network
        viewModel.selectedNetwork = network
        viewModel.receivingAddress = network.address
        viewModel.currentStep = 3
        viewModel.loadingState = .idle
        viewModel.isLoadingAddress = false
        
        return viewModel
    }
}
#endif
