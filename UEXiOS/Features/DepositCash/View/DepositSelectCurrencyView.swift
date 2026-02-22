//
//  DepositSelectCurrencyView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 23.01.2026.
//

import SwiftUI

struct DepositSelectCurrencyView: View {
    @EnvironmentObject var router: Router
    @ObservedObject var viewModel: DepositCashViewModel
    @State private var searchText: String = ""
    
    var body: some View {
        CurrencyPickerPopoverView(
            currencies: exchangeCurrencies,
            selectedCurrency: selectedExchangeCurrency,
            onSelect: { selected in
                if let match = viewModel.availableCurrencies.first(where: { $0.code == selected.code }) {
                    viewModel.selectedCurrency = match
                }
                DispatchQueue.main.async { router.pop() }
            },
            onDismiss: { DispatchQueue.main.async { router.pop() } },
            title: "Select Currency",
            searchPlaceholder: "Search",
            showsIcon: false,
            showsHeaderTitle: false
        )
        .navigationBarHidden(true)
        .navigationBarBackButtonHidden(true)
    }
    
    private var exchangeCurrencies: [ExchangeCurrency] {
        viewModel.availableCurrencies.map {
            ExchangeCurrency(
                id: currencyId($0.id),
                code: $0.code,
                name: $0.name,
                symbol: $0.code,
                logo: "",
                decimal: 2,
                balance: nil,
                balanceUsd: nil
            )
        }
    }
    
    private var selectedExchangeCurrency: ExchangeCurrency? {
        guard let selected = viewModel.selectedCurrency else { return nil }
        return ExchangeCurrency(
            id: currencyId(selected.id),
            code: selected.code,
            name: selected.name,
            symbol: selected.code,
            logo: "",
            decimal: 2,
            balance: nil,
            balanceUsd: nil
        )
    }

    private func currencyId(_ id: UUID) -> Int {
        abs(id.hashValue)
    }
}

struct DepositSelectCurrencyView_Previews: PreviewProvider {
    static var previews: some View {
        DepositSelectCurrencyView(viewModel: DepositCashViewModel(api: MockApiManager()))
            .environmentObject(Router())
    }
}

