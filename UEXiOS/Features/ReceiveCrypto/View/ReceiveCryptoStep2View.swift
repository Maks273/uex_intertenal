//
//  ReceiveCryptoStep2View.swift
//  UEXiOS
//
//  Created by Maks Paidych on 20.01.2026.
//

import SwiftUI

struct ReceiveCryptoStep2View: View {
    @EnvironmentObject private var router: Router
    @StateObject private var viewModel: ReceiveCryptoViewModel
    
    init(viewModel: ReceiveCryptoViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }
    
    var body: some View {
        BalanceSelectionListView(
            title: "Select network",
            emptyText: "No networks available",
            loadingState: viewModel.loadingState,
            onBack: {
                viewModel.previousStep()
                viewModel.selectedCrypto = nil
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
            guard viewModel.currentStep == 2, viewModel.selectedNetwork != nil else { return }
            viewModel.nextStep()
            router.push(.receiveCryptoStep3(viewModel))
        }
        .onAppear {
            if viewModel.currentStep != 2 {
                while viewModel.currentStep > 2 {
                    viewModel.previousStep()
                }
                while viewModel.currentStep < 2 {
                    viewModel.nextStep()
                }
            }
        }
        .toastable()
    }
}
