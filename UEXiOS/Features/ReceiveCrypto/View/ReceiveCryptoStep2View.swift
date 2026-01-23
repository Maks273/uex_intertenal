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
        .alert("Copied", isPresented: Binding(
            get: { viewModel.showCopySuccessAlert },
            set: { if !$0 { viewModel.showCopySuccessAlert = false } }
        )) {
            Button("OK") { }
        } message: {
            Text("Address copied to clipboard")
        }
    }
}
