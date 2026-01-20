//
//  ReceiveCryptoStep3View.swift
//  UEXiOS
//
//  Created by Maks Paidych on 20.01.2026.
//

import SwiftUI

struct ReceiveCryptoStep3View: View {
    @EnvironmentObject private var router: Router
    @StateObject private var viewModel: ReceiveCryptoViewModel
    
    init(viewModel: ReceiveCryptoViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }
    
    var body: some View {
        VStack(alignment: .center, spacing: 16) {
            UexNavigationView(title: "Receive crypto") {
                router.pop()
            }
            
            PaddedScrollView(verticalPadding: 0, horizontalPadding: 23) {
                VStack(alignment: .center, spacing: 20) {
                    QrCodeSection
                    
                    ReceivingAddressSection
                    
                    if let network = viewModel.selectedNetwork {
                        VStack(alignment: .leading, spacing: 10) {
                            NetworkTitleText(network: network)
                            
                            VStack(alignment: .leading, spacing: 10) {
                                WarningMessage(
                                    text: "Only receive token balance of \(network.currency.code) to this address, receiving any other Token will result in permanent loss."
                                )
                            }
                        }
                        .padding(.top, -5)
                    }
                    
                    Button {
                        viewModel.copyAddress()
                    } label: {
                        Text("Copy")
                            .customFont(font: .robotoBold, size: .headline)
                            .padding(.vertical, 8)
                            .buttonStyle(.primary)
                    }
                }
            }
        }
        .contentShape(Rectangle())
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
                .ignoresSafeArea()
                .scaledToFill()
        )
        .navigationBarBackButtonHidden()
    }
    
    private var QrCodeSection: some View {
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
    
    private var ReceivingAddressSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Receiving Address")
                .customFont(font: .robotoBold, size: .body)
                .foregroundStyle(.primaryText)
                .padding(.leading, 10)
            
            HStack(alignment: .center, spacing: 5) {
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
            .padding(.all, 10)
            .background(Color.white.opacity(0.05))
            .clipShape(RoundedRectangle(cornerRadius: 15))
            .overlay(
                RoundedRectangle(cornerRadius: 15)
                    .stroke(Color.primaryGreenBorder.opacity(0.1), lineWidth: 1)
            )
        }
        .padding(.bottom, 10)
    }
    
    private func NetworkTitleText(network: Balance) -> some View {
        let networkTitle = network.currency.chainTitle ?? network.currency.network
        let networkCode = network.currency.chainShortName ?? network.currency.network
        
        return Text("Receive \(network.currency.code) on \(networkCode) chain")
            .customFont(font: .robotoBold, size: .body)
            .foregroundStyle(.primaryText)
            .padding(.bottom, 5)
            .padding(.leading, 10)
    }
    
    private func WarningMessage(text: String) -> some View {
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
}
