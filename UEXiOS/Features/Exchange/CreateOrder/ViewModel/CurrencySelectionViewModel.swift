//
//  CurrencySelectionViewModel.swift
//  UEXiOS
//
//  Created by Maks Paidych on 21.01.2026.
//


import Combine
import Foundation

// MARK: - Currency Selection ViewModel
final class CurrencySelectionViewModel: ObservableObject {
    @Published var searchText: String = "" {
        didSet {
            updateFilteredCurrencies()
        }
    }
    @Published private(set) var filteredCurrencies: [ExchangeCurrency] = []

    private var currencies: [ExchangeCurrency]
    private let showsIcon: Bool
    private let prefetchLimit: Int = 30

    init(currencies: [ExchangeCurrency], showsIcon: Bool) {
        self.currencies = currencies
        self.showsIcon = showsIcon
        updateFilteredCurrencies()
    }

    func updateCurrencies(_ newCurrencies: [ExchangeCurrency]) {
        currencies = newCurrencies
        updateFilteredCurrencies()
    }

    private func updateFilteredCurrencies() {
        if searchText.isEmpty {
            filteredCurrencies = currencies
        } else {
            let term = searchText
            filteredCurrencies = currencies.filter { currency in
                currency.code.localizedCaseInsensitiveContains(term) ||
                currency.name.localizedCaseInsensitiveContains(term)
            }
        }
        prefetchLogos(for: filteredCurrencies)
    }

    private func prefetchLogos(for currencies: [ExchangeCurrency]) {
        guard showsIcon else { return }
        let urls = currencies.compactMap { $0.logoUrl }
        guard !urls.isEmpty else { return }
        ImageManager.shared.prefetchImages(urls: Array(urls.prefix(prefetchLimit)))
    }
}
