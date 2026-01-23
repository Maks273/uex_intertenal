//
//  ReceiveCryptoView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 07.12.2025.
//

import SwiftUI
import CoreImage.CIFilterBuiltins

struct ReceiveCryptoStep1View: View {
    @EnvironmentObject private var router: Router
    @StateObject private var viewModel: ReceiveCryptoViewModel
    
    init(viewModel: ReceiveCryptoViewModel) {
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
            guard viewModel.currentStep == 1, viewModel.selectedCrypto != nil else { return }
            viewModel.nextStep()
            router.push(.receiveCryptoStep2(viewModel))
        }
        .task { // TODO: replace with taskOnLoad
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

