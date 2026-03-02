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
    @State private var receiptItem: ReceiptPDFItem?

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
                            if !viewModel.totalAmountText.isEmpty {
                                HStack(spacing: 8) {
                                    Text("Transferred Amount")
                                        .customFont(font: .robotoBold, size: .body)
                                        .foregroundStyle(.primaryGreen)
                                    
                                    Spacer()
                                    
                                    Text(viewModel.totalAmountText)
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
                                if let url = viewModel.receiptPDFURL() {
                                    receiptItem = ReceiptPDFItem(url: url)
                                } else {
                                    ToastManager.shared.show(type: .error, message: "Failed to generate receipt.")
                                }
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
                                router.pop(count: viewModel.sendCryptoFlowPopCountToStart)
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
        .fullScreenCover(item: $receiptItem) { item in
            ReceiptPDFView(url: item.url, onDismiss: { receiptItem = nil })
        }
        .padding(.horizontal, 20)
        .toastable()
        .background(
            Image(.background2Ic)
                .resizable()
                .ignoresSafeArea()
                .scaledToFill()
        )
    }
    
    private var headerView: some View {
        UexNavigationView(title: "Transfer Complete") {
            router.pop(count: viewModel.sendCryptoFlowPopCountToStart)
        }
    }
}

#Preview {
    SendCryptoCompleteScreen(viewModel: SendCryptoViewModel(api: MockApiManager()))
        .environmentObject(Router())
}
