//
//  TransactionDetailsViewModel.swift
//  UEXiOS
//
//  Created by Maks Paidych on 02.12.2025.
//

import Foundation
import Combine
import SwiftUI
import UIKit

@MainActor class TransactionDetailsViewModel: ObservableObject {
    @Published private(set) var transactionDetails: TransactionDetails?
    @Published private(set) var loadingState: LoadingState = .idle
    /// When set, present ReceiptPDFView (fullScreenCover). Cleared on dismiss.
    @Published var receiptItem: ReceiptPDFItem?

    private let api: APIManagerProtocol
    let transaction: Transaction

    init(api: APIManagerProtocol, transaction: Transaction) {
        self.api = api
        self.transaction = transaction
    }

    // MARK: - Display (derived from transactionDetails ?? transaction)

    var pdfWebURL: URL? {
        URL(string: "\(EnvironmentConfig.webBaseURL)/v2/transactions/\(transaction.id)/pdf")
    }

    var displayCurrencyCode: String {
        transactionDetails?.currency.code ?? transaction.currency.code
    }

    var displayAmount: String {
        transactionDetails?.amount ?? transaction.amount
    }

    var displayTotal: String {
        transactionDetails?.total ?? transaction.total
    }

    var displayCurrencyLogoUrl: URL? {
        transactionDetails?.currency.logoUrl ?? transaction.currency.logoUrl
    }

    var displayCurrency: Currency {
        transactionDetails?.currency ?? transaction.currency
    }

    var displayTransactionTypeLabel: String {
        transactionDetails?.transactionType.label ?? transaction.transactionType.label
    }

    var displayFormattedDate: String {
        transactionDetails?.formattedDate ?? transaction.formattedDate
    }

    var displayStatusColor: Color {
        transactionDetails?.statusColor ?? transaction.statusColor
    }

    var displayExchangedAmountText: String {
        formattedAmountText(displayAmount, includeSign: false)
    }

    var displayTotalAmountText: String {
        formattedAmountText(displayTotal, includeSign: true)
    }

    var displayAmountTitleText: String {
        let lowercased = displayTransactionTypeLabel.lowercased()
        return lowercased.contains("exchange") ? "Exchanged Amount" : "Transaction Amount"
    }

    var displayTotalFeeText: String {
        if let other = transactionDetails?.feeOtherCurrency, let first = other.first,
           !first.amount.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            let formatted = first.amount.trimmingCharacters(in: .whitespacesAndNewlines).formattedDecimalCompact(usesGroupingSeparator: true)
            return "\(first.code) \(formatted)"
        }
        if let fees = transactionDetails?.fees, !fees.isEmpty {
            let feeLines = fees.map { fee in
                let formatted = fee.amount.formattedDecimal(precision: 8)
                let code = feeCurrencyCode(for: fee.currencyId)
                return "\(code) \(formatted)"
            }
            return feeLines.joined(separator: "\n")
        }
        let fee = transactionDetails?.totalFee ?? transaction.totalFee ?? "0"
        let feeDouble = Double(fee) ?? 0.0
        if feeDouble == 0.0 { return "-" }
        return formattedAmountText(fee, includeSign: false)
    }

    var displayUuid: String {
        transactionDetails?.uuid ?? transaction.uuid
    }

    var displayPaymentMethodName: String {
        transactionDetails?.paymentMethod.name ?? transaction.paymentMethod.name
    }

    var displayStatus: String {
        transactionDetails?.status ?? transaction.status
    }

    var displayNoteText: String? {
        let raw = transactionDetails?.note ?? transaction.note
        let trimmed = raw?.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let trimmed, !trimmed.isEmpty else { return nil }
        return trimmed
    }

    var displayWithdrawalAccountDetail: String? {
        let raw = transactionDetails?.detail.detail
        let trimmed = raw?.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let trimmed, !trimmed.isEmpty else { return nil }
        return trimmed
    }

    /// Generates receipt PDF and sets receiptItem for the view to present; shows error toast on failure.
    func openReceipt() {
        guard let url = receiptPDFURL() else {
            ToastManager.shared.show(type: .error, message: "Failed to generate receipt.")
            return
        }
        receiptItem = ReceiptPDFItem(url: url)
    }

    private func feeCurrencyCode(for currencyId: Int) -> String {
        if currencyId == 26 { return "UEXC" }
        return displayCurrencyCode
    }

    private func formattedAmountText(_ value: String, includeSign: Bool) -> String {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        let isNegative = trimmed.hasPrefix("-")
        let absoluteValue = isNegative ? String(trimmed.dropFirst()) : trimmed
        let formatted = absoluteValue.formattedDecimalCompact(usesGroupingSeparator: true)
        if includeSign {
            let sign = isNegative ? "-" : "+"
            return "\(displayCurrencyCode) \(sign)\(formatted)"
        }
        return "\(displayCurrencyCode) \(formatted)"
    }

    func loadTransactionDetails() async {
        guard loadingState != .loading else { return }
        loadingState = .loading
        
        do {
            let response = try await api.getTransactionDetails(id: transaction.id)
            transactionDetails = response.data
            loadingState = .success
        } catch {
            print("Error loading transaction details: \(error)")
            loadingState = .failure
        }
    }
    
    /// Builds TxModel from transaction (or details if loaded) and metadata for PDF generation.
    func txModelAndMetadata() -> (TxModel, [(title: String, value: String)]) {
        let tx: TxModel
        var metadata: [(title: String, value: String)] = []
        if let details = transactionDetails {
            tx = details.toTxModel()
            metadata = [
                ("Transaction Type", details.transactionType.label),
                ("Payment Method", details.paymentMethod.name),
                ("Transaction Fee", details.totalFee),
            ]
            if let note = details.note, !note.isEmpty {
                metadata.append(("Note", note))
            }
        } else {
            tx = transaction.toTxModel()
            metadata = [
                ("Transaction Type", transaction.transactionType.label),
                ("Payment Method", transaction.paymentMethod.name),
            ]
            if let fee = transaction.totalFee {
                metadata.append(("Transaction Fee", fee))
            }
        }
        return (tx, metadata)
    }

    /// Generates receipt PDF and returns its URL for presenting the receipt screen. Nil on failure.
    func receiptPDFURL() -> URL? {
        let (tx, metadata) = txModelAndMetadata()
        return TransactionPDFManager.generateTransactionPDF(tx: tx, metadata: metadata)
    }

    func downloadPDF() async {
        // No-op: PDF flow now opens receipt screen; share is from that screen.
    }
}
