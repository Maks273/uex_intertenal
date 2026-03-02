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
    @State private var receiptItem: ReceiptPDFItem?

    init(viewModel: TransactionDetailsViewModel, isPresented: Binding<Bool>) {
        _viewModel = StateObject(wrappedValue: viewModel)
        _isPresented = isPresented
    }
    
    private var transactionDetails: TransactionDetails? {
        viewModel.transactionDetails
    }
    
    private var currencyCode: String {
        transactionDetails?.currency.code ?? viewModel.transaction.currency.code
    }
    
    private var amount: String {
        transactionDetails?.amount ?? viewModel.transaction.amount
    }
    
    private var total: String {
        transactionDetails?.total ?? viewModel.transaction.total
    }
    
    private var currencyLogoUrl: URL? {
        transactionDetails?.currency.logoUrl ?? viewModel.transaction.currency.logoUrl
    }
    
    private var currency: Currency {
        transactionDetails?.currency ?? viewModel.transaction.currency
    }
    
    private var exchangedAmountText: String {
        formattedAmountText(amount, includeSign: false)
    }
    
    private var totalAmountText: String {
        formattedAmountText(total, includeSign: true)
    }
    
    private var transactionTypeLabel: String {
        transactionDetails?.transactionType.label ?? viewModel.transaction.transactionType.label
    }

    private var amountTitleText: String {
        let lowercased = transactionTypeLabel.lowercased()
        if lowercased.contains("exchange") {
            return "Exchanged Amount"
        }
        return "Transaction Amount"
    }
    
    private var totalFeeText: String {
        if let other = transactionDetails?.feeOtherCurrency, let first = other.first,
           !first.amount.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            let formatted = first.amount.trimmingCharacters(in: .whitespacesAndNewlines).formattedDecimalCompact(usesGroupingSeparator: true)
            return "\(first.code) \(formatted)"
        }
        if let fees = transactionDetails?.fees, !fees.isEmpty {
            let feeLines: [String] = fees.map { fee in
                let formatted = fee.amount.formattedDecimal(precision: 8)
                let code = feeCurrencyCode(for: fee.currencyId)
                return "\(code) \(formatted)"
            }
            return feeLines.joined(separator: "\n")
        }
        let fee = transactionDetails?.totalFee ?? viewModel.transaction.totalFee ?? "0"
        let feeDouble = Double(fee) ?? 0.0
        if feeDouble == 0.0 {
            return "-"
        }
        return formattedAmountText(fee, includeSign: false)
    }

    /// Known currency ids for fee display (API returns currency_id without code). 26 = UEXC.
    private func feeCurrencyCode(for currencyId: Int) -> String {
        if currencyId == 26 { return "UEXC" }
        return currencyCode
    }

    private func formattedAmountText(_ value: String, includeSign: Bool) -> String {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        let isNegative = trimmed.hasPrefix("-")
        let absoluteValue = isNegative ? String(trimmed.dropFirst()) : trimmed
        let formatted = absoluteValue.formattedDecimalCompact(usesGroupingSeparator: true)
        if includeSign {
            let sign = isNegative ? "-" : "+"
            return "\(currencyCode) \(sign)\(formatted)"
        }
        return "\(currencyCode) \(formatted)"
    }

    private var withdrawalAccountDetail: String? {
        let rawDetail = transactionDetails?.detail.detail
        let trimmedDetail = rawDetail?.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let trimmedDetail, !trimmedDetail.isEmpty else { return nil }
        return trimmedDetail
    }

    private var noteText: String? {
        let rawNote = transactionDetails?.note ?? viewModel.transaction.note
        let trimmedNote = rawNote?.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let trimmedNote, !trimmedNote.isEmpty else { return nil }
        return trimmedNote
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
                                RemoteImageView(imageUrl: currencyLogoUrl, currencyCode: currency.code)
                                    .frame(width: 60, height: 60)
                                    .aspectRatio(contentMode: .fit)
                                    .clipShape(Circle())
                                
                                VStack(alignment: .leading, spacing: 10) {
                                    Text(amountTitleText)
                                        .customFont(font: .robotoRegular, size: .body)
                                        .foregroundStyle(.tertiaryText)
                                    
                                    Text(exchangedAmountText)
                                        .customFont(font: .robotoBold, size: .headline)
                                        .foregroundStyle(.primaryText)
                                    
                                    Text(transactionDetails?.formattedDate ?? viewModel.transaction.formattedDate)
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
                                    Text(transactionDetails?.uuid ?? viewModel.transaction.uuid)
                                    Text(transactionDetails?.transactionType.label ?? viewModel.transaction.transactionType.label)
                                    Text(transactionDetails?.paymentMethod.name ?? viewModel.transaction.paymentMethod.name)
                                    Text(totalFeeText)
                                    Text(currencyCode)
                                    Text(transactionDetails?.status ?? viewModel.transaction.status)
                                        .foregroundStyle(transactionDetails?.statusColor ?? viewModel.transaction.statusColor)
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
                                    Text(amountTitleText)
                                        .customFont(font: .robotoBold, size: .body)
                                    
                                    Text("Total Amount")
                                        .customFont(font: .robotoBold, size: .body)
                                }
                                .foregroundStyle(.primaryText)
                                
                                VStack(alignment: .leading, spacing: 10) {
                                    Text(exchangedAmountText)
                                        .customFont(font: .robotoRegular, size: .body)
                                    
                                    Text(totalAmountText)
                                        .customFont(font: .robotoRegular, size: .body)
                                }
                                .foregroundStyle(.primaryText)
                                
                                Spacer()
                            }
                            .padding(15)
                            .background(.white.opacity(0.1))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                            
                            if let note = noteText {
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

                            if let detail = withdrawalAccountDetail {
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
                                if let url = viewModel.receiptPDFURL() {
                                    receiptItem = ReceiptPDFItem(url: url)
                                } else {
                                    ToastManager.shared.show(type: .error, message: "Failed to generate receipt.")
                                }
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
                .fullScreenCover(item: $receiptItem) { item in
                    ReceiptPDFView(url: item.url, onDismiss: { receiptItem = nil })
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

