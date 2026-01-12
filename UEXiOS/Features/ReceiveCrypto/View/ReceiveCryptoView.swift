//
//  ReceiveCryptoView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 07.12.2025.
//

import SwiftUI
import CoreImage.CIFilterBuiltins

struct ReceiveCryptoView: View {
    @StateObject private var viewModel: ReceiveCryptoViewModel
    
    init(viewModel: ReceiveCryptoViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }
    
    var body: some View {
        VStack(alignment: .center, spacing: 20) {
            headerView
            StepsView(currentStep: viewModel.currentStep, maxStep: viewModel.maxSteps)
            
            if viewModel.currentStep == 3 {
                ReceiveCryptoInfoView
            } else {
                searchBarView
                contentListView
            }
            
            Spacer()
            navigationButtonsView
        }
        .padding(.all, 20)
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
        .alert("Copied", isPresented: Binding(
            get: { viewModel.showCopySuccessAlert },
            set: { if !$0 { viewModel.showCopySuccessAlert = false } }
        )) {
            Button("OK") { }
        } message: {
            Text("Address copied to clipboard")
        }
    }
    
    // MARK: - Header
    
    private var headerView: some View {
        Text(viewModel.title)
            .customFont(font: .robotoBold, size: .title2)
            .foregroundStyle(.primaryText)
            .padding(.top, 20)
    }
    
    // MARK: - Search Bar
    
    private var searchBarView: some View {
        HStack(alignment: .center, spacing: 11) {
            Image(.searchIc)
            
            TextField("", text: $viewModel.searchText)
                .placeholder(when: viewModel.searchText.isEmpty) {
                    Text("Search")
                        .customFont(font: .robotoMedium, size: .body)
                        .foregroundStyle(.tertiaryText)
                }
                .customFont(font: .robotoMedium, size: .body)
                .foregroundStyle(.primaryText)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
                .padding(.trailing, 10)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 7.5)
        .background(.white.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 35))
    }
    
    // MARK: - Content List
    
    private var contentListView: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if viewModel.currentStep == 1 {
                    cryptosListContent
                } else if viewModel.currentStep == 2 {
                    networksListContent
                }
            }
        }
        .frame(maxHeight: 400)
    }
    
    private var cryptosListContent: some View {
        Group {
            if viewModel.isLoading {
                loadingView
            } else if viewModel.filteredCryptos.isEmpty {
                emptyStateView(message: "No cryptocurrencies available")
            } else {
                ForEach(viewModel.filteredCryptos) { crypto in
                    CryptoBalanceItemView(
                        balance: crypto,
                        isSelected: viewModel.selectedCrypto?.id == crypto.id,
                        onTap: {
                            viewModel.selectCrypto(crypto)
                        }
                    )
                }
            }
        }
    }
    
    private var networksListContent: some View {
        Group {
            if viewModel.isLoading {
                loadingView
            } else if viewModel.filteredNetworks.isEmpty {
                emptyStateView(message: "No networks available")
            } else {
                ForEach(viewModel.filteredNetworks) { network in
                    CryptoBalanceItemView(
                        balance: network,
                        isSelected: viewModel.selectedNetwork?.id == network.id,
                        onTap: {
                            viewModel.selectNetwork(network)
                        }
                    )
                }
            }
        }
    }
    
    private var loadingView: some View {
        ProgressView()
            .padding(.vertical, 20)
            .frame(maxWidth: .infinity)
    }
    
    private func emptyStateView(message: String) -> some View {
        Text(message)
            .customFont(font: .robotoRegular, size: .body)
            .foregroundStyle(.tertiaryText)
            .padding(.vertical, 20)
            .frame(maxWidth: .infinity)
    }
    
    // MARK: - Navigation Buttons
    
    private var navigationButtonsView: some View {
        Group {
            if viewModel.currentStep == 3 {
                step3ButtonsView
            } else {
                step1And2ButtonsView
            }
        }
    }
    
    private var step3ButtonsView: some View {
        HStack(alignment: .center, spacing: 10) {
            backButton
            Spacer()
            copyButton
        }
    }
    
    private var step1And2ButtonsView: some View {
        HStack(alignment: .center, spacing: 10) {
            if viewModel.currentStep > 1 {
                backButton
                Spacer()
            }
            confirmButton
        }
    }
    
    private var backButton: some View {
        Button {
            viewModel.previousStep()
        } label: {
            HStack(spacing: 10) {
                Image(.backSmallIc)
                Text("BACK")
            }
            .customFont(font: .robotoRegular, size: .footnote)
            .foregroundStyle(.tertiaryText)
            .padding(.vertical, 10)
            .padding(.horizontal, 15)
            .background(.white.opacity(0.1))
            .clipShape(RoundedRectangle(cornerRadius: 25))
        }
    }
    
    private var confirmButton: some View {
        let isDisabled: Bool
        if viewModel.currentStep == 1 {
            isDisabled = viewModel.selectedCrypto == nil
        } else if viewModel.currentStep == 2 {
            isDisabled = viewModel.selectedNetwork == nil || 
                        (viewModel.receivingAddress == nil && !viewModel.isLoadingAddress) ||
                        viewModel.isLoadingAddress
        } else {
            isDisabled = false
        }
        
        return Button {
            viewModel.nextStep()
        } label: {
            HStack {
                if viewModel.currentStep == 2 && viewModel.isLoadingAddress {
                    ProgressView()
                        .scaleEffect(0.8)
                        .padding(.trailing, 8)
                }
                Text("Confirm")
            }
            .buttonStyle(.primary, isDisabled: isDisabled)
        }
        .disabled(isDisabled)
    }
    
    private var copyButton: some View {
        Button {
            viewModel.copyAddress()
        } label: {
            Text("Copy")
                .buttonStyle(.primary)
        }
    }
    
    // MARK: - Step 3 Info View
    
    private var ReceiveCryptoInfoView: some View {
        ScrollView {
            VStack(alignment: .center, spacing: 20) {
                qrCodeSection
                receivingAddressSection
                warningMessagesSection
            }
            .padding(.horizontal, 20)
        }
    }
    
    private var qrCodeSection: some View {
        VStack(spacing: 10) {
            if let address = viewModel.receivingAddress {
                QRCodeView(address: address)
                    .frame(width: 200, height: 200)
                    .clipShape(RoundedRectangle(cornerRadius: 20))
            } else {
                ProgressView()
                    .frame(width: 200, height: 200)
            }
            
            Text("RECEIVING ADDRESS QR CODE")
                .customFont(font: .robotoRegular, size: .footnote)
                .foregroundStyle(.primaryText)
        }
    }
    
    private var receivingAddressSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Receiving Address")
                .customFont(font: .robotoBold, size: .body)
                .foregroundStyle(.primaryText)
            
            HStack(alignment: .top, spacing: 10) {
                Text(viewModel.receivingAddress ?? "Loading address...")
                    .customFont(font: .robotoRegular, size: .body)
                    .foregroundStyle(.primaryText)
                    .lineLimit(nil)
                    .multilineTextAlignment(.leading)
                
                Spacer()
                
                Button {
                    viewModel.copyAddress()
                } label: {
                    Image(.copyIc)
                        .foregroundStyle(.primaryText)
                }
            }
            .padding(.vertical, 10)
            .padding(.horizontal, 20)
            .background(Color.white.opacity(0.05))
            .clipShape(RoundedRectangle(cornerRadius: 15))
        }
        .padding(.bottom, 10)
    }
    
    private var warningMessagesSection: some View {
        Group {
            if let network = viewModel.selectedNetwork {
                VStack(alignment: .leading, spacing: 10) {
                    networkTitleText(network: network)
                    
                    VStack(alignment: .leading, spacing: 10) {
                        warningMessage(
                            text: "Only receive \(network.currency.code) to this address, receiving any other Token will result in permanent loss."
                        )
                        
                        warningMessage(
                            text: "DO NOT send anything other than the underlying cryptocurrency asset to this address, if you send assets of another network or NFT to this address - they will be irretrievably lost."
                        )
                    }
                }
            }
        }
    }
    
    private func networkTitleText(network: Balance) -> some View {
        let networkTitle = network.currency.chainTitle ?? network.currency.network
        let networkCode = network.currency.chainShortName ?? network.currency.network
        
        return Text("Receive \(network.currency.code) on \(networkTitle)(\(networkCode)) chain")
            .customFont(font: .robotoBold, size: .body)
            .foregroundStyle(.primaryText)
            .padding(.bottom, 5)
    }
    
    private func warningMessage(text: String) -> some View {
        Text(text)
            .customFont(font: .robotoRegular, size: .body)
            .foregroundStyle(.primaryText)
            .padding(.vertical, 10)
            .padding(.horizontal, 20)
            .background(Color.primaryYellow.opacity(0.1))
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(Color.primaryYellow, lineWidth: 1)
            )
    }
    
    // MARK: - Crypto Balance Item View
    
    private func CryptoBalanceItemView(balance: Balance, isSelected: Bool, onTap: @escaping () -> Void) -> some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .center, spacing: 10) {
                    itemIcon(for: balance)
                    itemText(for: balance)
                    Spacer()
                    
                    // Show loading indicator for selected network on step 2
                    if viewModel.currentStep == 2 && isSelected && viewModel.isLoadingAddress {
                        ProgressView()
                            .scaleEffect(0.8)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 7.5)
                .background(isSelected ? Color.primaryBlue.opacity(0.1) : Color(hex: "#081327"))
                
                Rectangle()
                    .frame(height: 1)
                    .foregroundStyle(.white.opacity(0.1))
            }
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private func itemIcon(for balance: Balance) -> some View {
        Group {
            if viewModel.currentStep == 2, let chainIconUrl = balance.currency.chainIconUrl {
                RemoteImageView(imageUrl: chainIconUrl, currencyCode: balance.currency.network)
                    .frame(width: 28, height: 28)
                    .clipShape(Circle())
            } else {
                RemoteImageView(imageUrl: balance.currency.logoUrl, currencyCode: balance.currency.code)
                    .frame(width: 28, height: 28)
                    .clipShape(Circle())
            }
        }
    }
    
    private func itemText(for balance: Balance) -> some View {
        Group {
            if viewModel.currentStep == 2 {
                let networkTitle = balance.currency.chainTitle ?? balance.currency.network
                let networkCode = balance.currency.chainShortName ?? balance.currency.network
                let displayText = "\(networkTitle)(\(networkCode))"
                Text(displayText)
                    .customFont(font: .robotoBold, size: .headline)
                    .foregroundStyle(.primaryText)
            } else {
                Text(balance.currency.code)
                    .customFont(font: .robotoBold, size: .headline)
                    .foregroundStyle(.primaryText)
            }
        }
    }
}

#Preview {
    ReceiveCryptoView(viewModel: ReceiveCryptoViewModel(api: MockApiManager()))
        .preferredColorScheme(.dark)
}
