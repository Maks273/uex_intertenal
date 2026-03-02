//
//  DepositCashCompleteView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 23.01.2026.
//

import SwiftUI

struct DepositCashCompleteView: View {
    @EnvironmentObject var router: Router
    @ObservedObject var viewModel: DepositCashViewModel
    @State private var receiptItem: ReceiptPDFItem?

    var body: some View {
        ZStack {
            Image(.background2Ic)
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
            VStack {
                UexNavigationView(title: "Deposit Complete") {
                    router.popToRoot()
                }
                .padding(.horizontal, 23)
                
                
                SuccessCompleteView(
                    title: "SUCCESS!",
                    message: "Money has been successfully deposited to your wallet",
                    primaryInfo: {
                        HStack(spacing: 8) {
                            Text("Deposited Amount")
                                .customFont(font: .robotoBold, size: .body)
                                .foregroundStyle(.primaryGreen)
                            
                            Spacer()
                            
                            Text(viewModel.totalText)
                                .customFont(font: .robotoBold, size: .body)
                                .foregroundStyle(.primaryGreen)
                        }
                        .padding(.vertical, 15)
                        .padding(.horizontal, 14)
                        .frame(maxWidth: .infinity)
                        .background(Color.primaryGreen.opacity(0.1))
                        .clipShape(RoundedRectangle(cornerRadius: 10))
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
                        PrimaryActionButton(title: "View Wallet") {
                            router.popToRoot()
                        }
                    }
                )
                .padding()
                Spacer()
            }
        }
        .fullScreenCover(item: $receiptItem) { item in
            ReceiptPDFView(url: item.url, onDismiss: { receiptItem = nil })
        }
        .navigationBarHidden(true)
        .padding(.top, 35)
    }
}

struct DepositCashCompleteView_Previews: PreviewProvider {
    static var previews: some View {
        let viewModel = DepositCashViewModel(api: MockApiManager())
        viewModel.amountText = "500"
        return DepositCashCompleteView(viewModel: viewModel)
            .environmentObject(Router())
    }
}

