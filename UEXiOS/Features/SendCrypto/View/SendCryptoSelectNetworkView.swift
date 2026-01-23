//
//  SendCryptoSelectNetworkView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 22.01.2026.
//

import SwiftUI

struct SendCryptoSelectNetworkView: View {
    @EnvironmentObject private var router: Router
    @StateObject private var viewModel: SendCryptoViewModel
    
    init(viewModel: SendCryptoViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }
    
    var body: some View {
        BalanceSelectionListView(
            title: "Select network",
            emptyText: "No networks available",
            loadingState: viewModel.loadingState,
            onBack: {
                router.pop()
            },
            onRefresh: {
                await viewModel.load()
            },
            searchText: $viewModel.searchText,
            selectedItem: $viewModel.selectedNetwork,
            balances: viewModel.filteredNetworks,
            titleText: { network in
                let networkTitle = network.currency.chainTitle ?? network.currency.network
                let networkCode = network.currency.chainShortName ?? network.currency.network
                return "\(networkTitle)(\(networkCode))"
            },
            imageURL: { $0.currency.chainIconUrl },
            currencyCode: { $0.currency.code }
        )
        .onChange(of: viewModel.selectedNetwork?.id) { _ in
            guard viewModel.selectedNetwork != nil else { return }
            router.push(.sendCryptoForm(viewModel))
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
    SendCryptoSelectNetworkView(viewModel: SendCryptoViewModel(api: MockApiManager()))
        .environmentObject(Router())
}

