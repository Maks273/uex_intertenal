//
//  TransactionDetailsView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 02.12.2025.
//

import SwiftUI

struct TransactionDetailsView: View {
    @StateObject private var viewModel: TransactionDetailsViewModel
    @Binding var isPresented: Bool

    init(viewModel: TransactionDetailsViewModel, isPresented: Binding<Bool>) {
        _viewModel = StateObject(wrappedValue: viewModel)
        _isPresented = isPresented
    }

    var body: some View {
        ZStack(alignment: .top) {
            Image(.backgraundBlur)
                .resizable()
                .ignoresSafeArea()
        
            VStack {
                    HStack {
                        Text("Transaction Details")
                            .customFont(font: .robotoBold, size: .title2)
                            .foregroundStyle(.primaryText)
                        
                        Spacer()
                        
                        Button {
                            isPresented = false
                        } label: {
                            Image(.closeIc)
                                .resizable()
                                .scaledToFill()
                                .foregroundStyle(.primaryGrayIcons)
                                .frame(width: 16, height: 16)
                                .padding(14.5)
                                .background(Color.white.opacity(0.08))
                                .clipShape(Circle())
                        }
                    }
                    .padding(.horizontal, 23)
                    .padding(.top, 20)
                    
                    
                    PaddedScrollView(ignoresSafeArea: false, verticalPadding: 12, horizontalPadding: 16) {
                        VStack {
                            HStack(alignment: .center, spacing: 14) {
                                RemoteImageView(imageUrl: viewModel.displayCurrencyLogoUrl, currencyCode: viewModel.displayCurrency.code)
                                    .frame(width: 60, height: 60)
                                    .aspectRatio(contentMode: .fit)
                                    .clipShape(Circle())
                                
                                VStack(alignment: .leading, spacing: 10) {
                                    Text(viewModel.displayAmountTitleText)
                                        .customFont(font: .robotoRegular, size: .body)
                                        .foregroundStyle(.tertiaryText)
                                    
                                    Text(viewModel.displayExchangedAmountText)
                                        .customFont(font: .robotoBold, size: .headline)
                                        .foregroundStyle(.primaryText)
                                    
                                    Text(viewModel.displayFormattedDate)
                                        .customFont(font: .robotoRegular, size: .body)
                                        .foregroundStyle(.primaryText)
                                }
                                
                                Spacer()
                            }
                            .padding(20)
                            .background(
                                LinearGradient(
                                    gradient: Gradient(colors: [
                                        Color(hex: "00FFAE").opacity(0.09),
                                        Color.primaryBlue.opacity(0.09)
                                    ]),
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                            
                            HStack(alignment: .top, spacing: 24) {
                                VStack(alignment: .leading, spacing: 15) {
                                    Text("Transaction ID")
                                    Text("Transaction Type")
                                    Text("Payment Method")
                                    Text("Transaction Fee")
                                    Text("Currency")
                                    Text("Status")
                                }
                                .customFont(font: .robotoBold, size: .body)
                                .foregroundStyle(.primaryText)
                                
                                VStack(alignment: .leading, spacing: 15) {
                                    Text(viewModel.displayUuid)
                                    Text(viewModel.displayTransactionTypeLabel)
                                    Text(viewModel.displayPaymentMethodName)
                                    Text(viewModel.displayTotalFeeText)
                                    Text(viewModel.displayCurrencyCode)
                                    Text(viewModel.displayStatus)
                                        .foregroundStyle(viewModel.displayStatusColor)
                                }
                                .customFont(font: .robotoRegular, size: .body)
                                .foregroundStyle(.primaryText)
                                
                                Spacer()
                            }
                            .padding(.vertical, 15)
                            .padding(.horizontal, 16)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(.white.opacity(0.1), lineWidth: 1)
                            )
                            
                            HStack(alignment: .center, spacing: 10) {
                                VStack(alignment: .leading, spacing: 10) {
                                    Text(viewModel.displayAmountTitleText)
                                        .customFont(font: .robotoBold, size: .body)
                                    
                                    Text("Total Amount")
                                        .customFont(font: .robotoBold, size: .body)
                                }
                                .foregroundStyle(.primaryText)
                                
                                VStack(alignment: .leading, spacing: 10) {
                                    Text(viewModel.displayExchangedAmountText)
                                        .customFont(font: .robotoRegular, size: .body)
                                    
                                    Text(viewModel.displayTotalAmountText)
                                        .customFont(font: .robotoRegular, size: .body)
                                }
                                .foregroundStyle(.primaryText)
                                
                                Spacer()
                            }
                            .padding(15)
                            .background(.white.opacity(0.1))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                            
                            if let note = viewModel.displayNoteText {
                                HStack {
                                    Text("Note")
                                        .customFont(font: .robotoBold, size: .body)
                                        .foregroundStyle(.primaryText)
                                        .padding(.leading, 20)
                                    Spacer()
                                }
                                .padding(.top, 15)
                                VStack(alignment: .leading, spacing: 10) {
                                    HStack(spacing: 10) {
                                        Text(note)
                                            .customFont(font: .robotoRegular, size: .body)
                                            .foregroundStyle(.primaryText)
                                            .lineLimit(3)
                                        
                                        Spacer()
                                    }
                                }
                                .padding(.vertical, 14)
                                .padding(.horizontal, 16)
                                .background(.white.opacity(0.06))
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                            }

                            if let detail = viewModel.displayWithdrawalAccountDetail {
                                VStack(alignment: .leading, spacing: 10) {
                                    Text("Details")
                                        .customFont(font: .robotoBold, size: .body)
                                        .foregroundStyle(.primaryText)
                                    
                                    Text(detail)
                                        .customFont(font: .robotoRegular, size: .body)
                                        .foregroundStyle(.primaryText)
                                        .lineLimit(3)
                                }
                                .padding(.vertical, 14)
                                .padding(.horizontal, 16)
                                .background(.white.opacity(0.06))
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                            }
                            
                            Button {
                                viewModel.openReceipt()
                            } label: {
                                Text("PDF")
                                    .customFont(font: .robotoBold, size: .headline)
                                    .foregroundStyle(.primaryBlue)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 14)
                                    .overlay {
                                        RoundedRectangle(cornerRadius: 35)
                                            .stroke(Color.primaryBlue, lineWidth: 1)
                                    }
                            }
                            .padding(.top, 2)
                        }
                    }
                }
            .background(Color.primaryBackground.ignoresSafeArea(edges: .bottom))
            .clipShape(RoundedCorner(radius: 22, corners: [.topLeft, .topRight]))
                .task {
                    await viewModel.loadTransactionDetails()
                }
                .fullScreenCover(item: $viewModel.receiptItem) { item in
                    ReceiptPDFView(url: item.url, onDismiss: { viewModel.receiptItem = nil })
                }
                .toastable()
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .ignoresSafeArea(edges: .bottom)
        }
    }


#Preview {
    let currency = Currency(
        name: "Bitcoin",
        code: "BTC",
        symbol: "฿",
        decimal: 8,
        logo: "1729117947.png"
    )
    let transactionType = TransactionType(
        type: 6,
        label: "Exchange To",
        description: ""
    )
    let paymentMethod = PaymentMethod(
        type: 20,
        label: "Exchange"
    )
    let transaction = Transaction(
        id: 7978,
        endUserId: nil,
        paymentMethod: paymentMethod,
        merchantId: nil,
        uuid: "6377C488F82CF",
        transactionType: transactionType,
        amount: "0.00010292",
        chargePercentage: "0.00000000",
        chargeFixed: "0.00000020",
        total: "0.00010292",
        totalFee: "0.00000020",
        status: "Success",
        createdAt: "2026-01-15 16:18:20",
        updatedAt: "2026-01-15 16:18:20",
        currency: currency,
        confirmations: 0,
        referenceId: 7977,
        note: "fgjkfjd",
        userEnd: nil,
        metadata: nil
    )
    let details = TransactionDetails(
        id: transaction.id,
        endUserId: nil,
        currencyId: 10,
        paymentMethod: paymentMethod,
        merchantId: nil,
        referenceId: 7977,
        uuid: transaction.uuid,
        transactionType: transactionType,
        amount: transaction.amount,
        totalFee: transaction.totalFee ?? "0",
        feeOtherCurrency: nil,
        fees: nil,
        chargePercentage: transaction.chargePercentage,
        chargeFixed: transaction.chargeFixed,
        total: transaction.total,
        note: nil,
        status: transaction.status,
        createdAt: transaction.createdAt,
        updatedAt: transaction.updatedAt,
        detail: DetailWrapper(detail: "addr1qy2pw6rgzxn4uyp6tzlz3c7480359fpcnm7fkus98lsvdlaqw4p5zjtfndqg"),
        userEnd: UserEnd(
            id: 1,
            firstName: "Alexandr",
            lastName: "Jonson",
            fullName: "Alexandr Jonson",
            email: "alex@example.com"
        ),
        currency: currency
    )
    let viewModel = TransactionDetailsViewModel(api: MockApiManager(), transaction: transaction)
    
    
    TransactionDetailsView(
        viewModel: viewModel,
        isPresented: .constant(true)
    )
    .background(.primaryBackground)
}

