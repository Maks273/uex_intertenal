//
//  WithdrawSelectCurrencyView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 23.01.2026.
//

import SwiftUI

struct WithdrawSelectCurrencyView: View {
    @EnvironmentObject var router: Router
    @ObservedObject var viewModel: WithdrawCashViewModel
    @State private var searchText: String = ""
    
    var body: some View {
        CurrencyPickerPopoverView(
            currencies: exchangeCurrencies,
            selectedCurrency: selectedExchangeCurrency,
            onSelect: { selected in
                if let match = viewModel.availableCurrencies.first(where: { $0.id == selected.id }) {
                    viewModel.selectedCurrency = match
                }
                router.pop()
            },
            onDismiss: { router.pop() },
            title: "Select currency",
            searchPlaceholder: "Search",
            showsIcon: true,
            showsHeaderTitle: false
        )
        .task {
            await viewModel.ensureCurrenciesLoaded()
        }
        .navigationBarHidden(true)
    }
    
    private var exchangeCurrencies: [ExchangeCurrency] {
        viewModel.availableCurrencies.map {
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
    }
    
    private var selectedExchangeCurrency: ExchangeCurrency? {
        guard let selected = viewModel.selectedCurrency else { return nil }
        return ExchangeCurrency(
            id: selected.id,
            code: selected.code,
            name: selected.name,
            symbol: selected.symbol,
            logo: selected.logo,
            decimal: selected.decimal,
            balance: nil,
            balanceUsd: nil
        )
    }
}

struct WithdrawSelectCurrencyView_Previews: PreviewProvider {
    static var previews: some View {
        WithdrawSelectCurrencyView(viewModel: WithdrawCashViewModel(api: MockApiManager()))
            .environmentObject(Router())
    }
}

