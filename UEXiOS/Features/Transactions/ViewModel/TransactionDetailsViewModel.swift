//
//  TransactionDetailsViewModel.swift
//  UEXiOS
//
//  Created by Maks Paidych on 02.12.2025.
//

import Foundation
import Combine
import UIKit

@MainActor class TransactionDetailsViewModel: ObservableObject {
    @Published private(set) var transactionDetails: TransactionDetails?
    @Published private(set) var loadingState: LoadingState = .idle
    
    var pdfWebURL: URL? {
        URL(string: "\(EnvironmentConfig.webBaseURL)/v2/transactions/\(transaction.id)/pdf")
    }
    
    private let api: APIManagerProtocol
    let transaction: Transaction
    
    init(api: APIManagerProtocol, transaction: Transaction) {
        self.api = api
        self.transaction = transaction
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
