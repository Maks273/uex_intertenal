//
//  ReceiveCryptoView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 07.12.2025.
//

import SwiftUI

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
                
                VStack(alignment: .leading, spacing: 0) {
                    //                    HStack(alignment: .center) {
                    //                        Text("Recent Searches")
                    //                            .customFont(font: .robotoBold, size: .footnote)
                    //                            .foregroundStyle(.primaryText)
                    //
                    //                        if viewModel.currentStep == 1 {
                    //                            Text("ADA")
                    //                                .customFont(font: .robotoRegular, size: .footnote)
                    //                                .foregroundStyle(.primaryText)
                    //                                .padding(.vertical, 5)
                    //                                .padding(.horizontal, 10)
                    //                                .background(.white.opacity(0.1))
                    //                                .clipShape(RoundedRectangle(cornerRadius: 15))
                    //                                .padding(.leading, -5)
                    //                        }
                    //
                    //                        Spacer()
                    //
                    //                        Button {
                    //
                    //                        } label: {
                    //                            Image(.trashCanIc)
                    //                        }
                    //                    }
                    //                    .padding(.horizontal, 20)
                    //                    .padding(.vertical, 8)
                    //                    .frame(maxWidth: .infinity, alignment: .center)
                    //                    .background(.white.opacity(0.1))
                    //                    .cornerRadius(15, corners: [.topLeft, .topRight])
                    //                    .overlay(
                    //                        RoundedRectangle(cornerRadius: 15)
                    //                            .inset(by: 0.5)
                    //                            .stroke(.white.opacity(0.1), lineWidth: 1)
                    //                    )
                    
                    if viewModel.currentStep == 1 {
                        CryptoItemView(icon: Image(.adaIc), text1: "ADA", text2: "Cardano")
                        CryptoItemView(icon: Image(.bnbIc), text1: "BNB", text2: "Binance coin")
                        CryptoItemView(icon: Image(.btcIc), text1: "BTC", text2: "Bitcion")
                        CryptoItemView(icon: Image(.ethIc), text1: "ETH", text2: "Ethereum")
                        CryptoItemView(icon: Image(.dogeIc), text1: "DOGE", text2: "Dogecoin")
                    } else {
                        CryptoItemView(icon: Image(.trc20Ic), text1: "TRC20", text2: "")
                    }
                }
                .padding(.top, -10)
            }
            
            Spacer()
            
            HStack(alignment: .center, spacing: 10) {
                if viewModel.currentStep > 1 {
                    Button {
                        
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
                        .buttonStyle(.primary)
                }
            }
            
        }
        .padding(.all, 20)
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
        VStack(alignment: .center, spacing: 10) {
            Image(.qrIc)
            
            Text("Receiving Address Qr Code".uppercased())
                .customFont(font: .robotoRegular, size: .footnote)
            
            VStack(alignment: .leading, spacing: 10) {
                Text("Receiving Address")
                    .customFont(font: .robotoBold, size: .body)
                
                    .padding(.leading, 20)
                
                HStack(alignment: .top, spacing: 10) {
                    Text("addr1qy2pw6rgzxn4uyp6tzlz3c7480359fpcnm7fkus98lsvdlaqw4p5zjtfnqd")
                        .customFont()
                    
                    Image(.copyIc)
                }
                .padding(.vertical, 10)
                .padding(.horizontal, 20)
                .overlay {
                    RoundedRectangle(cornerRadius: 15)
                        .inset(by: 0.5)
                        .stroke(.primaryGreen.opacity(0.1), lineWidth: 1)
                }
            }
            .padding(.bottom, 10)
            
            VStack(alignment: .leading, spacing: 10) {
                Text("Receive USDT on TRX chain")
                    .customFont(font: .robotoBold, size: .body)
                
                    .padding(.leading, 20)
                
                Text("Only receive token balance of USDT to this address, receiving any other Token will result in permanent loss.")
                    .customFont()
                    .padding(.vertical, 10)
                    .padding(.horizontal, 20)
                    .background(.primaryYellow.opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
            }
        }
        .foregroundStyle(.primaryText)
    }
    
    func CryptoItemView(icon: Image, text1: String, text2: String) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .center, spacing: 10) {
                icon
                
                Text(text1)
                    .customFont(font: .robotoBold, size: .headline)
                    .foregroundStyle(.primaryText)
                
                Text(text2)
                    .customFont()
                    .foregroundStyle(.tertiaryText)
                
                Spacer()
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 7.5)
            .background(Color(hex: "#081327"))
            
            Rectangle()
                .frame(height: 1)
                .foregroundStyle(.white.opacity(0.1))
        }
    }
}
