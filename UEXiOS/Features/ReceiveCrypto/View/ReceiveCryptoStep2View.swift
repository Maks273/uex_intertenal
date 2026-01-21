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
        VStack(alignment: .center, spacing: 16) {
            UexNavigationView(title: "Select network") {
                router.pop()
            }
            
            UexSearchBar(searchText: $viewModel.searchText)
                .padding(.horizontal, 23)
            
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if viewModel.filteredCryptos.isEmpty {
                        Spacer()
                        
                        Text("No networks available")
                            .customFont(font: .robotoBold, size: .body)
                            .foregroundStyle(.tertiaryText)
                            .padding(.all, 20)
                            .frame(maxWidth: .infinity)
                        
                        Spacer()
                    } else {
                        ForEach(Array(viewModel.filteredNetworks.enumerated()), id: \.element.id) { index, network in
                            let networkTitle = network.currency.chainTitle ?? network.currency.network
                            let networkCode = network.currency.chainShortName ?? network.currency.network
                            let displayText = "\(networkTitle)(\(networkCode))"
                            
                            CryptoBalanceItemView(
                                title: displayText,
                                isSelected: viewModel.selectedNetwork?.id == network.id,
                                showTopDivider: index == 0,
                                imageURL: network.currency.chainIconUrl,
                                currencyCode: network.currency.code,
                                onTap: {
                                    viewModel.selectNetwork(network)
                                    viewModel.nextStep()
                                    router.push(.receiveCryptoStep3(viewModel))
                                }
                            )
                        }
                    }
                }
                .overlay(alignment: .center) {
                    if viewModel.loadingState == .loading {
                        TwoCircleSpinner()
                    }
                }
            }
            .refreshable {
                await viewModel.loadData()
            }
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
        .background(
            Image(.background2Ic)
                .resizable()
                .ignoresSafeArea()
                .scaledToFill()
        )
        .navigationBarBackButtonHidden()
    }
}
