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
            Text(viewModel.title)
                .customFont(font: .robotoBold, size: .title2)
                .foregroundStyle(.primaryText)
                .padding(.top, 20)
            
            StepsView(currentStep: viewModel.currentStep, maxStep: viewModel.maxSteps)
            
            if viewModel.currentStep == 3 {
                ReceiveCryptoInfoView
            } else {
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
                        .padding(.trailing, 10)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 7.5)
                .background(.white.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 35))
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        if viewModel.currentStep == 1 {
                            if viewModel.isLoading {
                                ProgressView()
                                    .padding(.vertical, 20)
                                    .frame(maxWidth: .infinity)
                            } else if viewModel.filteredCryptos.isEmpty {
                                Text("No cryptocurrencies available")
                                    .customFont(font: .robotoRegular, size: .body)
                                    .foregroundStyle(.tertiaryText)
                                    .padding(.vertical, 20)
                                    .frame(maxWidth: .infinity)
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
                        } else if viewModel.currentStep == 2 {
                            if viewModel.isLoading {
                                ProgressView()
                                    .padding(.vertical, 20)
                                    .frame(maxWidth: .infinity)
                            } else if viewModel.filteredNetworks.isEmpty {
                                Text("No networks available")
                                    .customFont(font: .robotoRegular, size: .body)
                                    .foregroundStyle(.tertiaryText)
                                    .padding(.vertical, 20)
                                    .frame(maxWidth: .infinity)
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
                }
                .frame(maxHeight: 400)
            }
            
            Spacer()
            
            if viewModel.currentStep == 3 {
                // Step 3: Show BACK and Copy buttons
                HStack(alignment: .center, spacing: 10) {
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
                    
                    Spacer()
                    
                    Button {
                        if let address = viewModel.receivingAddress {
                            UIPasteboard.general.string = address
                        }
                    } label: {
                        Text("Copy")
                            .buttonStyle(.primary)
                    }
                }
            } else {
                // Steps 1 and 2: Show BACK and Confirm buttons
                let isButtonDisabled = (viewModel.currentStep == 1 && viewModel.selectedCrypto == nil) ||
                    (viewModel.currentStep == 2 && (viewModel.selectedNetwork == nil || viewModel.receivingAddress == nil))
                
                HStack(alignment: .center, spacing: 10) {
                    if viewModel.currentStep > 1 {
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
                        
                        Spacer()
                    }
                    
                    Button {
                        viewModel.nextStep()
                    } label: {
                        Text("Confirm")
                            .buttonStyle(.primary, isDisabled: isButtonDisabled)
                    }
                    .disabled(isButtonDisabled)
                }
            }
            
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
        //        .gradientBackground2()
        //        .clipShape(RoundedRectangle(cornerRadius: 35))
        //        .overlay {
        //            RoundedRectangle(cornerRadius: 35)
        //                .inset(by: 0.5)
        //                .stroke(.primaryGreen.opacity(0.1), lineWidth: 1)
        //        }
        //        .padding(.all, 10)
    }
    
    var ReceiveCryptoInfoView: some View {
        ScrollView {
            VStack(alignment: .center, spacing: 20) {
                if let address = viewModel.receivingAddress {
                    QRCodeView(address: address)
                        .frame(width: 200, height: 200)
                } else {
                    ProgressView()
                        .frame(width: 200, height: 200)
                }
                
                Text("RECEIVING ADDRESS QR CODE")
                    .customFont(font: .robotoRegular, size: .footnote)
                    .foregroundStyle(.primaryText)
                
                VStack(alignment: .leading, spacing: 10) {
                    Text("Receiving Address")
                        .customFont(font: .robotoBold, size: .body)
                        .foregroundStyle(.primaryText)
                        .padding(.leading, 20)
                    
                    HStack(alignment: .top, spacing: 10) {
                        Text(viewModel.receivingAddress ?? "Loading address...")
                            .customFont(font: .robotoRegular, size: .body)
                            .foregroundStyle(.primaryText)
                            .lineLimit(nil)
                            .multilineTextAlignment(.leading)
                        
                        Spacer()
                        
                    Button {
                        if let address = viewModel.receivingAddress {
                            UIPasteboard.general.string = address
                        }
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
                
                // Warning messages
                if let network = viewModel.selectedNetwork {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Receive \(network.currency.code) on \(network.currency.network) chain")
                            .customFont(font: .robotoBold, size: .body)
                            .foregroundStyle(.primaryText)
                            .padding(.leading, 20)
                            .padding(.bottom, 5)
                        
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Only receive \(network.currency.code) to this address, receiving any other Token will result in permanent loss.")
                                .customFont(font: .robotoRegular, size: .body)
                                .foregroundStyle(.primaryText)
                                .padding(.vertical, 10)
                                .padding(.horizontal, 20)
                                .background(Color.primaryGreen.opacity(0.1))
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                            
                            Text("DO NOT send anything other than the underlying cryptocurrency asset to this address, if you send assets of another network or NFT to this address - they will be irretrievably lost.")
                                .customFont(font: .robotoRegular, size: .body)
                                .foregroundStyle(.primaryText)
                                .padding(.vertical, 10)
                                .padding(.horizontal, 20)
                                .background(Color.primaryGreen.opacity(0.1))
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                        }
                    }
                }
            }
            .padding(.horizontal, 20)
        }
    }
    
    func CryptoBalanceItemView(balance: Balance, isSelected: Bool, onTap: @escaping () -> Void) -> some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .center, spacing: 10) {
                    if viewModel.currentStep == 2, let chainIconUrl = balance.currency.chainIconUrl {
                        RemoteImageView(imageUrl: chainIconUrl, currencyCode: balance.currency.network)
                            .frame(width: 28, height: 28)
                    } else {
                        RemoteImageView(imageUrl: balance.currency.logoUrl, currencyCode: balance.currency.code)
                            .frame(width: 28, height: 28)
                    }
                    
                    VStack(alignment: .leading, spacing: 2) {
                        if viewModel.currentStep == 2 {
                            Text(balance.currency.network.isEmpty ? balance.currency.code : balance.currency.network)
                                .customFont(font: .robotoBold, size: .headline)
                                .foregroundStyle(.primaryText)
                            
                            Text("\(balance.currency.code) \(balance.currency.name)")
                                .customFont(font: .robotoRegular, size: .subheadline)
                                .foregroundStyle(.tertiaryText)
                        } else {
                            Text(balance.currency.code)
                                .customFont(font: .robotoBold, size: .headline)
                                .foregroundStyle(.primaryText)
                            
                            Text(balance.currency.name)
                                .customFont(font: .robotoRegular, size: .subheadline)
                                .foregroundStyle(.tertiaryText)
                        }
                    }
                    
                    Spacer()
                    
                    if isSelected {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(.primaryBlue)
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
}

#Preview {
    ReceiveCryptoView(viewModel: ReceiveCryptoViewModel(api: MockApiManager()))
        .preferredColorScheme(.dark)
}
