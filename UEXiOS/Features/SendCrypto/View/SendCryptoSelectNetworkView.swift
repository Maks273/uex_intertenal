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
        VStack(alignment: .center, spacing: 16) {
            UexNavigationView(title: "Select network") {
                router.pop()
            }
            
            UexSearchBar(searchText: $viewModel.searchText)
                .padding(.horizontal, 23)
            
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if viewModel.filteredNetworks.isEmpty {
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
                                    router.push(.sendCryptoForm(viewModel))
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
        .background(
            Image(.background2Ic)
                .resizable()
                .ignoresSafeArea()
                .scaledToFill()
        )
        .navigationBarBackButtonHidden()
    }
}

#Preview {
    SendCryptoSelectNetworkView(viewModel: SendCryptoViewModel(api: MockApiManager()))
        .environmentObject(Router())
}

