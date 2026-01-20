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
                                    viewModel.nextStep()
                                    router.push(.receiveCryptoStep2(viewModel))
                                }
                            )
                        }
                    }
                }
                .overlay(alignment: .center) {
                    if viewModel.isLoading {
                        TwoCircleSpinner()
                    }
                }
            }
            .refreshable {
                await viewModel.loadData()
            }
        }
        .task { // TODO: replace with taskOnLoad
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

struct CryptoBalanceItemView: View {
    let title: String
    let isSelected: Bool
    let showTopDivider: Bool
    let imageURL: URL?
    let currencyCode: String
    let onTap: (() -> Void)
    
    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 0) {
                if showTopDivider {
                    Rectangle()
                        .frame(height: 1)
                        .foregroundStyle(.white.opacity(0.1))
                }
                
                HStack(alignment: .center, spacing: 10) {
                    if let imageURL {
                        RemoteImageView(imageUrl: imageURL, currencyCode: currencyCode)
                            .frame(width: 28, height: 28)
                            .clipShape(Circle())
                    }
                    
                    Text(title)
                        .customFont(font: .robotoBold, size: .headline)
                        .foregroundStyle(.primaryText)
                    
                    Spacer()
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 7.5)
                .background(isSelected ? Color.primaryBlue.opacity(0.1) : .clear)
                
                Rectangle()
                    .frame(height: 1)
                    .foregroundStyle(.white.opacity(0.1))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
    }
}
