//
//  SendCryptoSelectCryptoView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 22.01.2026.
//

import SwiftUI

struct SendCryptoSelectCryptoView: View {
    @EnvironmentObject private var router: Router
    @StateObject private var viewModel: SendCryptoViewModel
    
    init(viewModel: SendCryptoViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }
    
    var body: some View {
        BalanceSelectionListView(
            title: "Select crypto",
            emptyText: "No cryptocurrencies available",
            loadingState: viewModel.loadingState,
            onBack: {
                router.pop()
            },
            onRefresh: {
                await viewModel.load()
            },
            searchText: $viewModel.searchText,
            selectedItem: $viewModel.selectedCrypto,
            balances: viewModel.filteredCryptos,
            titleText: { $0.currency.code },
            imageURL: { $0.currency.logoUrl },
            currencyCode: { $0.currency.code }
        )
        .onChange(of: viewModel.selectedCrypto?.id) { _ in
            guard viewModel.selectedCrypto != nil else { return }
            router.push(.sendCryptoSelectNetwork(viewModel))
        }
        .task {
            await viewModel.load()
        }
        .alert("Error", isPresented: Binding(
            get: { viewModel.errorMessage != nil },
            set: { if !$0 { viewModel.errorMessage = nil } }
        )) {
            Button("OK") { }
        } message: {
            if let error = viewModel.errorMessage {
                Text(error)
            }
        }
    }
}

#Preview {
    SendCryptoSelectCryptoView(viewModel: SendCryptoViewModel(api: MockApiManager()))
        .environmentObject(Router())
}

