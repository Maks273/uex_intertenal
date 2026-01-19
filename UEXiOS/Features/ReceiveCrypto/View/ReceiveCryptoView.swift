//
//  ReceiveCryptoView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 07.12.2025.
//

import SwiftUI
import CoreImage.CIFilterBuiltins

struct ReceiveCryptoView: View {
    @EnvironmentObject private var router: Router
    @StateObject private var viewModel: ReceiveCryptoViewModel
    @Environment(\.dismiss) private var dismiss
    
    init(viewModel: ReceiveCryptoViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }
    
    var body: some View {
        VStack(alignment: .center, spacing: 16) {
            headerView
            
            if viewModel.currentStep == 3 {
                ReceiveCryptoInfoView
            } else {
                searchBarView
                contentListView
                    .padding(.horizontal, -20)
            }
        }
        .padding(.horizontal, 20)
        .contentShape(Rectangle())
        .onTapGesture {
            hideKeyboard()
        }
        .onAppear {
            NotificationCenter.default.post(name: .hideTabBar, object: nil)
            NotificationCenter.default.post(name: .hideTopBar, object: nil)
        }
        .onDisappear {
            NotificationCenter.default.post(name: .showTabBar, object: nil)
            NotificationCenter.default.post(name: .showTopBar, object: nil)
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
                .scaledToFill()
                .ignoresSafeArea()
        )
    }
    
    // MARK: - Header
    
    private var headerView: some View {
        HStack {
            RoundIconButton(
                image: Image(.backSmallIc),
                imageSize: CGSize(width: 6, height: 16),
            ) {
                router.pop()
                if viewModel.currentStep > 1 {
                    viewModel.previousStep()
                } else {
                    NotificationCenter.default.post(name: .navigateToDashboard, object: nil)
                    dismiss()
                }
            }
            
            Spacer()
            
            Text(viewModel.title.capitalized)
                .customFont(font: .robotoBold, sizeValue: 20)
                .foregroundStyle(.primaryText)
            
            Spacer()
            
            Color.clear
                .frame(width: 36, height: 36)
        }
    }
    
    // MARK: - Search Bar
    
    private var searchBarView: some View {
        HStack(alignment: .center, spacing: 11) {
            Image(.searchIc)
            
            TextField("", text: $viewModel.searchText)
                .placeholder(when: viewModel.searchText.isEmpty) {
                    Text("Search")
                        .customFont(font: .robotoMedium, sizeValue: 14)
                        .foregroundStyle(.tertiaryText)
                }
                .customFont(font: .robotoMedium, size: .body)
                .foregroundStyle(.primaryText)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
                .padding(.trailing, 10)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(.white.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 20))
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
            .background(Color.clear)
        }
        .background(Color.clear)
        .refreshable {
            await viewModel.loadData()
        }
    }
    
    private var cryptosListContent: some View {
        Group {
            if viewModel.isLoading {
                loadingView
            } else if viewModel.filteredCryptos.isEmpty {
                emptyStateView(message: "No cryptocurrencies available")
            } else {
                ForEach(Array(viewModel.filteredCryptos.enumerated()), id: \.element.id) { index, crypto in
                    CryptoBalanceItemView(
                        balance: crypto,
                        isSelected: viewModel.selectedCrypto?.id == crypto.id,
                        showTopDivider: index == 0,
                        onTap: {
                            viewModel.selectCrypto(crypto)
                            viewModel.nextStep()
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
                ForEach(Array(viewModel.filteredNetworks.enumerated()), id: \.element.id) { index, network in
                    CryptoBalanceItemView(
                        balance: network,
                        isSelected: viewModel.selectedNetwork?.id == network.id,
                        showTopDivider: index == 0,
                        onTap: {
                            viewModel.selectNetwork(network)
                            viewModel.nextStep()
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
    
    // MARK: - Step 3 Info View
    
    private var ReceiveCryptoInfoView: some View {
        ScrollView {
            VStack(alignment: .center, spacing: 20) {
                qrCodeSection
                receivingAddressSection
                warningMessagesSection
                copyButtonSection
            }
        }
        .refreshable {
            await viewModel.loadData()
        }
    }
    
    private var qrCodeSection: some View {
        VStack(spacing: 10) {
            if let address = viewModel.receivingAddress {
                QRCodeView(address: address)
                    .frame(width: 200, height: 200)
            } else {
                TwoCircleSpinner(size: 40, lineWidth: 4)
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
                .padding(.leading, 10)
            
            HStack(alignment: .center, spacing: 10) {
                Text(viewModel.receivingAddress ?? "Loading address...")
                    .customFont(font: .robotoRegular, size: .body)
                    .foregroundStyle(.primaryText)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                    .padding(8)
                
                Spacer()
                
                Button {
                    viewModel.copyAddress()
                } label: {
                    Image(.copyIc)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 30, height: 30)
                        .foregroundStyle(.primaryGrayIcons)
                }
            }
            .padding(.vertical, 10)
            .padding(.horizontal, 20)
            .background(Color.white.opacity(0.05))
            .clipShape(RoundedRectangle(cornerRadius: 15))
            .overlay(
                RoundedRectangle(cornerRadius: 15)
                    .stroke(Color.primaryGreenBorder.opacity(0.1), lineWidth: 1)
            )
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
                            text: "Only receive token balance of \(network.currency.code) to this address, receiving any other Token will result in permanent loss."
                        )
                    }
                }
            }
        }
    }
    
    private func networkTitleText(network: Balance) -> some View {
        let networkTitle = network.currency.chainTitle ?? network.currency.network
        let networkCode = network.currency.chainShortName ?? network.currency.network
        
        return Text("Receive \(network.currency.code) on \(networkCode) chain")
            .customFont(font: .robotoBold, sizeValue: 14)
            .foregroundStyle(.primaryText)
            .padding(.bottom, 5)
            .padding(.leading, 10)
    }
    
    private func warningMessage(text: String) -> some View {
        HStack(alignment: .center, spacing: 12) {
            ZStack {
                Circle()
                    .fill(Color.primaryYellow.opacity(0.2))
                    .frame(width: 23, height: 23)
                
                Circle()
                    .fill(Color.primaryYellow)
                    .frame(width: 21, height: 21)
                
                Image(systemName: "exclamationmark")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(Color.black.opacity(0.8))
            }
            
            Text(text)
                .customFont(font: .robotoRegular, size: .body)
                .foregroundStyle(.primaryText)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, 15)
        .padding(.horizontal, 20)
        .background(Color.primaryYellow.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }

    private var copyButtonSection: some View {
        Button {
            viewModel.copyAddress()
        } label: {
            Text("Copy")
                .customFont(font: .robotoBold, sizeValue: 16)
                .padding(.vertical, 8)
                .buttonStyle(.primary)
        }
    }
    
    // MARK: - Crypto Balance Item View
    
    private func CryptoBalanceItemView(
        balance: Balance,
        isSelected: Bool,
        showTopDivider: Bool,
        onTap: @escaping () -> Void
    ) -> some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 0) {
                if showTopDivider {
                    Rectangle()
                        .frame(height: 1)
                        .foregroundStyle(.white.opacity(0.1))
                }
                
                HStack(alignment: .center, spacing: 10) {
                    itemIcon(for: balance)
                    itemText(for: balance)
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
    ReceiveCryptoView(viewModel: .previewStep3())
        .preferredColorScheme(.dark)
}
