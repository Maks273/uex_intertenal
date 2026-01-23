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
    
    private var filteredItems: [CurrencyDetail] {
        guard !searchText.isEmpty else { return viewModel.availableCurrencies }
        return viewModel.availableCurrencies.filter {
            $0.code.localizedCaseInsensitiveContains(searchText) ||
            $0.name.localizedCaseInsensitiveContains(searchText)
        }
    }
    
    var body: some View {
        ZStack(alignment: .top) {
            Image(.backgraundBlur)
                .resizable()
                .ignoresSafeArea()
            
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
            .background(Color.primaryBackground.ignoresSafeArea(edges: .bottom))
            .clipShape(RoundedCorner(radius: 23, corners: [.topLeft, .topRight]))
            .ignoresSafeArea(edges: .bottom)
        }
        .onChange(of: viewModel.selectedCurrency) { _, _ in
            router.pop()
        }
    }
}

struct WithdrawSelectCurrencyView_Previews: PreviewProvider {
    static var previews: some View {
        WithdrawSelectCurrencyView(viewModel: WithdrawCashViewModel(api: MockApiManager()))
            .environmentObject(Router())
    }
}

