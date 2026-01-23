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
    
    private var filteredItems: [CurrencyOption] {
        guard !searchText.isEmpty else { return viewModel.availableCurrencies }
        return viewModel.availableCurrencies.filter {
            $0.code.localizedCaseInsensitiveContains(searchText) ||
            $0.name.localizedCaseInsensitiveContains(searchText)
        }
    }
    
    var body: some View {
        SimpleSelectionListView(
            title: "Select currency",
            showsSearch: true,
            searchText: $searchText,
            selectedItem: $viewModel.selectedCurrency,
            items: filteredItems,
            emptyText: "No currencies available",
            onClose: { router.pop() }
        ) { item, isSelected in
            HStack(spacing: 12) {
                Circle()
                    .fill(Color.primaryGreen)
                    .frame(width: 24, height: 24)
                    .overlay(
                        Text(item.code.prefix(1))
                            .customFont(font: .robotoBold, size: .body)
                            .foregroundStyle(.primaryText)
                    )
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(item.code)
                        .customFont(font: .robotoBold, size: .headline)
                        .foregroundStyle(.primaryText)
                    Text(item.name)
                        .customFont(font: .robotoRegular, size: .body)
                        .foregroundStyle(.secondaryText)
                }
                
                Spacer()
                
                if isSelected {
                    Image(systemName: "checkmark")
                        .foregroundStyle(.primaryGreen)
                }
            }
            .padding(.vertical, 12)
        }
        .onChange(of: viewModel.selectedCurrency) { _, _ in
            router.pop()
        }
    }
}

struct DepositSelectCurrencyView_Previews: PreviewProvider {
    static var previews: some View {
        DepositSelectCurrencyView(viewModel: DepositCashViewModel(api: MockApiManager()))
            .environmentObject(Router())
    }
}

