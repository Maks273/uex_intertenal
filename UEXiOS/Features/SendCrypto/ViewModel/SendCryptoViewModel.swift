//
//  SendCryptoViewModel.swift
//  UEXiOS
//
//  Created by Maks Paidych on 22.01.2026.
//

import Foundation
import Combine
import UIKit


struct SendCryptoAddress: Identifiable, Hashable {
    let id = UUID()
    let address: String
    let network: String
}

@MainActor class SendCryptoViewModel: ObservableObject, LoadableViewModel {
    @Published private(set) var currentStep: Int = 1
    @Published var searchText: String = ""
    @Published private(set) var availableCryptos: [Balance] = []
    @Published private(set) var availableNetworks: [Balance] = []
    @Published var selectedCrypto: Balance?
    @Published var selectedNetwork: Balance?
    @Published private(set) var loadingState: LoadingState = .idle
    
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
    
    @Published var recipientText: String = ""
    @Published var amountText: String = ""
    @Published var savedAddresses: [SendCryptoAddress] = []
    @Published var selectedAddress: SendCryptoAddress?
    
    @Published var pdfErrorMessage: String? {
        didSet {
            if let pdfErrorMessage = pdfErrorMessage, !pdfErrorMessage.isEmpty {
                ToastManager.shared.show(type: .error, message: pdfErrorMessage)
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    self.pdfErrorMessage = nil
                }
            }
        }
    }
    
    let api: APIManagerProtocol
    private let balancesRepository: BalancesRepository
    private var allBalances: [Balance] = []
    private var cancellables = Set<AnyCancellable>()
    
    init(api: APIManagerProtocol, preselectedBalance: Balance? = nil) {
        self.api = api
        self.balancesRepository = BalancesRepository(api: api)
        
        $selectedCrypto
            .removeDuplicates(by: { $0?.id == $1?.id })
            .sink { [weak self] crypto in
                guard let self else { return }
                guard crypto != nil else { return }
                self.selectedNetwork = nil
                self.searchText = ""
                self.currentStep = 2
            }
            .store(in: &cancellables)
        
        $selectedNetwork
            .removeDuplicates(by: { $0?.id == $1?.id })
            .sink { [weak self] network in
                guard let self else { return }
                guard network != nil else { return }
                self.searchText = ""
                self.currentStep = 3
            }
            .store(in: &cancellables)
        $selectedAddress
            .removeDuplicates(by: { $0?.id == $1?.id })
            .sink { [weak self] address in
                guard let self else { return }
                guard let address else { return }
                self.recipientText = address.address
            }
            .store(in: &cancellables)

        if let balance = preselectedBalance {
            selectedCrypto = balance
        }
    }
    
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
    
    var filteredAddresses: [SendCryptoAddress] {
        if searchText.isEmpty {
            return savedAddresses
        }
        return savedAddresses.filter { address in
            address.address.localizedCaseInsensitiveContains(searchText) ||
            address.network.localizedCaseInsensitiveContains(searchText)
        }
    }
    
    var selectedNetworkDisplayName: String {
        guard let selectedNetwork = selectedNetwork else { return "" }
        let title = selectedNetwork.currency.chainTitle ?? selectedNetwork.currency.network ?? ""
        let code = selectedNetwork.currency.chainShortName ?? selectedNetwork.currency.network ?? ""
        if title.isEmpty {
            return selectedNetwork.currency.code
        }
        return "\(title) (\(code))"
    }
    
    var selectedCurrencyCode: String {
        if let selectedNetwork = selectedNetwork {
            return selectedNetwork.currency.code
        }
        return selectedCrypto?.currency.code ?? ""
    }
    
    var accountNameText: String {
        "UEX.US"
    }
    
    var feeText: String {
        "0%+0"
    }
    
    var transferAmountText: String {
        let formattedAmount = amountText.formattedDecimal()
        guard !formattedAmount.isEmpty, !selectedCurrencyCode.isEmpty else { return "" }
        return "\(formattedAmount) \(selectedCurrencyCode)"
    }
    
    var totalAmountText: String {
        transferAmountText
    }
    
    var isReviewEnabled: Bool {
        let sanitized = amountText
            .replacingOccurrences(of: ",", with: "")
            .replacingOccurrences(of: " ", with: "")
        let amount = Decimal(string: sanitized, locale: Locale(identifier: "en_US_POSIX")) ?? 0
        return amount > 0 && !recipientText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    func loadData() async {
        guard loadingState != .loading else { return }
        loadingState = .loading
        
        do {
            if let balances = await balancesRepository.loadEnrichedBalances() {
                allBalances = balances
                availableCryptos = uniqueCryptos(from: balances)
                availableNetworks = balances.filter { !isMetal($0) && $0.currency.type != "fiat" }
                loadingState = .success
                return
            }
            
            loadingState = .failure
            ToastManager.shared.show(type: .error, message: "Failed to load cryptocurrencies. Please try again.")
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
            loadingState = .failure
            ToastManager.shared.show(type: .error, message: "Failed to load cryptocurrencies. Please try again.")
        }
    }
    
    func selectCrypto(_ crypto: Balance) {
        selectedCrypto = crypto
    }
    
    func selectNetwork(_ network: Balance) {
        selectedNetwork = network
    }
    
    func selectAddress(_ address: SendCryptoAddress) {
        selectedAddress = address
    }
    
    func setMaxAmount() {
        let balance = selectedNetwork?.balance ?? selectedCrypto?.balance ?? ""
        amountText = balance.formattedDecimal()
    }
    
    func confirmTransfer() {
        currentStep = 5
        ToastManager.shared.show(type: .success, message: "Money has been transferred successfully")
    }
    
    func load() async {
        await loadData()
    }
    
    func openTransferPDF() {
        ToastManager.shared.show(type: .warning, message: "PDF export is not available yet.")
    }

    func copyRecipientAddress() {
        let trimmed = recipientText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        UIPasteboard.general.string = trimmed
        ToastManager.shared.show(type: .success, message: "Address copied to clipboard")
    }
    
    private func isMetal(_ balance: Balance) -> Bool {
        let type = (balance.currency.type ?? "").lowercased()
        if type == "metal" || type == "commodities" { return true }
        if (balance.currency.chainShortName ?? "").uppercased() == "METAL" { return true }
        return false
    }

    private func uniqueCryptos(from balances: [Balance]) -> [Balance] {
        let nonFiatBalances = balances.filter { !isMetal($0) && $0.currency.type != "fiat" }
        let baseBalances = nonFiatBalances.filter { $0.currency.isBase == true }
        let sourceBalances = baseBalances.isEmpty ? nonFiatBalances : baseBalances
        var seenCurrencyIds = Set<Int>()
        var uniqueCryptos: [Balance] = []
        
        for balance in sourceBalances {
            if !seenCurrencyIds.contains(balance.currency.id) {
                seenCurrencyIds.insert(balance.currency.id)
                uniqueCryptos.append(balance)
            }
        }
        
        return uniqueCryptos
    }
}
