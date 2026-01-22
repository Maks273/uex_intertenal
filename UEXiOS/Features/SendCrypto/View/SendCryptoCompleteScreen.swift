//
//  SendCryptoCompleteScreen.swift
//  UEXiOS
//
//  Created by Maks Paidych on 22.01.2026.
//

import SwiftUI

struct SendCryptoCompleteScreen: View {
    @EnvironmentObject private var router: Router
    @StateObject private var viewModel: SendCryptoViewModel
    
    init(viewModel: SendCryptoViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }
    
    var body: some View {
        VStack(alignment: .center, spacing: 15) {
            headerView
            
            PaddedScrollView(isFixedHeight: true, verticalPadding: 0, horizontalPadding: 0) {
                VStack(alignment: .center, spacing: 10) {
                    SuccessCompleteView(
                        title: "SUCCESS!",
                        message: "Money has been transferred successfully",
                        primaryInfo: {
                            if !viewModel.transferAmountText.isEmpty {
                                HStack(spacing: 8) {
                                    Text("Transferred Amount")
                                        .customFont(font: .robotoBold, size: .body)
                                        .foregroundStyle(.primaryGreen)
                                    
                                    Spacer()
                                    
                                    Text(viewModel.transferAmountText)
                                        .customFont(font: .robotoBold, size: .body)
                                        .foregroundStyle(.primaryGreen)
                                }
                                .padding(.vertical, 15)
                                .padding(.horizontal, 14)
                                .frame(maxWidth: .infinity)
                                .background(Color.primaryGreen.opacity(0.1))
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                            }
                        },
                        secondaryInfo: {
                            EmptyView()
                        },
                        leftButton: {
                            Button {
                                viewModel.openTransferPDF()
                            } label: {
                                Text("PDF")
                                    .customFont(font: .robotoBold, size: .body)
                                    .foregroundStyle(.primaryBlue)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 15)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 35)
                                            .stroke(.primaryBlue, lineWidth: 1)
                                    )
                            }
                        },
                        rightButton: {
                            Button {
                                router.pop(count: 2)
                            } label: {
                                Text("Send Again")
                                    .customFont(font: .robotoBold, size: .headline)
                                    .padding(.vertical, 4)
                                    .buttonStyle(.primary)
                            }
                        }
                    )
                    
                    Spacer()
                }
            }
        }
        .padding(.horizontal, 20)
        .alert("Error", isPresented: $viewModel.showPDFErrorAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(viewModel.pdfErrorMessage ?? "Failed to download PDF. Please try again.")
        }
        .background(
            Image(.background2Ic)
                .resizable()
                .ignoresSafeArea()
                .scaledToFill()
        )
    }
    
    private var headerView: some View {
        HStack(spacing: 12) {
            RoundIconButton(
                image: Image(.backSmallIc),
                imageSize: CGSize(width: 6, height: 16),
            ) {
                router.pop()
            }
            
            Spacer()
            
            Text("Transfer complete")
                .customFont(font: .robotoBold, size: .title2)
                .foregroundStyle(.primaryText)
            
            Spacer()
            
            Color.clear
                .frame(width: 40, height: 40)
        }
    }
}

#Preview {
    SendCryptoCompleteScreen(viewModel: SendCryptoViewModel(api: MockApiManager()))
        .environmentObject(Router())
}

