//
//  ExchangeCompleteView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 19.01.2026.
//

import SwiftUI

struct ExchangeCompleteView: View {
    @ObservedObject var viewModel: ExchangeViewModel
    @State private var receiptItem: ReceiptPDFItem?

    let onExchangeAgain: (() -> Void)?

    init(viewModel: ExchangeViewModel, onExchangeAgain: (() -> Void)? = nil) {
        self.viewModel = viewModel
        self.onExchangeAgain = onExchangeAgain
    }

    var body: some View {
        Group {
            if let purchase = viewModel.purchaseCompleteDisplay {
                purchaseCompleteContent(purchase: purchase)
            } else {
                exchangeCompleteContent
            }
        }
        .fullScreenCover(item: $receiptItem) { item in
            ReceiptPDFView(url: item.url, onDismiss: { receiptItem = nil })
        }
    }

    private func openReceipt() {
        if let url = viewModel.receiptPDFURL() {
            receiptItem = ReceiptPDFItem(url: url)
        } else {
            ToastManager.shared.show(type: .error, message: "Transaction not found. Cannot generate PDF.")
        }
    }

    private func purchaseCompleteContent(purchase: PurchaseCompleteDisplay) -> some View {
        SuccessCompleteView(
            title: "SUCCESS!",
            message: "Your crypto has been successfully purchased.",
            primaryInfo: {
                KeyValueListView(padding: 14, cornerRadius: 10, backgroundColor: .clear) {
                    KeyValueRowView(title: "You received", value: purchase.youReceivedText, valueColor: .primaryGreen, showsDivider: true)
                    KeyValueRowView(title: "Total charged", value: purchase.totalChargedText, showsDivider: false)
                }
                .frame(maxWidth: .infinity)
            },
            secondaryInfo: { EmptyView() },
            leftButton: {
                Button {
                    openReceipt()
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
                    onExchangeAgain?()
                }
            }
        )
    }

    private var exchangeCompleteContent: some View {
        SuccessCompleteView(
            title: "SUCCESS!",
            message: "Currency exchange has been completed successfully",
            primaryInfo: {
                if let result = viewModel.exchangeResult {
                    HStack(alignment: .center, spacing: 12) {
                        let formattedFrom = viewModel.fromAmount.formattedDecimal()
                        Text("\(formattedFrom) \(result.currencyFrom.code)")
                        Image(.exchangeIc)
                            .renderingMode(.template)
                            .resizable()
                            .frame(width: 16, height: 16)
                            .foregroundStyle(.primaryGreen)
                        let formattedConvert = result.convert.formattedDecimal()
                        Text("\(result.currencyTo.code) \(formattedConvert)")
                    }
                    .customFont(font: .robotoBold, size: .body)
                    .foregroundStyle(.primaryGreen)
                    .padding(.vertical, 15)
                    .frame(maxWidth: .infinity)
                    .background(Color.primaryGreen.opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }
            },
            secondaryInfo: {
                if let result = viewModel.exchangeResult,
                   let newBalance = result.newBalance,
                   !newBalance.isEmpty {
                    let formattedBalance = newBalance.formattedDecimal(
                        precision: result.currencyTo.decimal,
                        usesGroupingSeparator: true
                    )
                    HStack {
                        Spacer()
                        Text("New balance wallet")
                        Text("\(result.currencyTo.code) \(formattedBalance)")
                        Spacer()
                    }
                    .customFont(font: .robotoBold, size: .body)
                    .foregroundStyle(.primaryText)
                    .padding(.vertical, 15)
                    .padding(.horizontal, 14)
                    .background(Color.white.opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }
            },
            leftButton: {
                Button {
                    openReceipt()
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
                PrimaryActionButton(title: "Exchange Again") {
                    if let onExchangeAgain {
                        onExchangeAgain()
                    } else {
                        viewModel.exchangeAgain()
                    }
                }
            }
        )
    }
}

// MARK: - Preview
private struct ExchangeCompletePreviewWrapper: View {
    @StateObject private var viewModel = ExchangeViewModel(api: MockApiManager())
    @State private var didSetup = false
    
    var body: some View {
        ExchangeCompleteView(viewModel: viewModel)
            .task {
                guard !didSetup else { return }
                didSetup = true
                
                await viewModel.loadCurrencies()
                guard let fromCurrency = viewModel.availableCurrencies.first(where: { $0.code == "USD" }) ?? viewModel.availableCurrencies.first,
                      let toCurrency = viewModel.availableCurrencies.first(where: { $0.code == "BTC" }) ?? viewModel.availableCurrencies.dropFirst().first
                else {
                    return
                }
                
                viewModel.selectFromCurrency(fromCurrency)
                viewModel.selectToCurrency(toCurrency)
                viewModel.fromAmount = "1"
                await viewModel.calculateRate()
                
                viewModel.nextStep()
                viewModel.nextStep()
            }
    }
}

#Preview("Exchange Complete") {
    ExchangeCompletePreviewWrapper()
}

