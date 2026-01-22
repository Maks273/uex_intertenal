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
        VStack(alignment: .center, spacing: 16) {
            UexNavigationView(title: "Select crypto") {
                router.pop()
            }
            
            UexSearchBar(searchText: $viewModel.searchText)
                .padding(.horizontal, 23)
            
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if viewModel.filteredCryptos.isEmpty {
                        Spacer()
                        
                        Text("No cryptocurrencies available")
                            .customFont(font: .robotoBold, size: .body)
                            .foregroundStyle(.tertiaryText)
                            .padding(.all, 20)
                            .frame(maxWidth: .infinity)
                        
                        Spacer()
                    } else {
                        ForEach(Array(viewModel.filteredCryptos.enumerated()), id: \.element.id) { index, crypto in
                            CryptoBalanceItemView(
                                title: crypto.currency.code,
                                isSelected: viewModel.selectedCrypto?.id == crypto.id,
                                showTopDivider: index == 0,
                                imageURL: crypto.currency.logoUrl,
                                currencyCode: crypto.currency.code,
                                onTap: {
                                    viewModel.selectCrypto(crypto)
                                    router.push(.sendCryptoSelectNetwork(viewModel))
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
        .task {
            await viewModel.loadData()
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
    SendCryptoSelectCryptoView(viewModel: SendCryptoViewModel(api: MockApiManager()))
        .environmentObject(Router())
}

