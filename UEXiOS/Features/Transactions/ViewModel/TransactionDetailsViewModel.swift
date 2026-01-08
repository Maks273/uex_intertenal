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
    
    private let api: APIManagerProtocol
    private let transaction: Transaction
    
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
    
    func downloadPDF() async {
        do {
            let pdfData = try await api.downloadTransactionPDF(id: transaction.id)
            // Save PDF to documents directory
            let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            let pdfPath = documentsPath.appendingPathComponent("transaction_\(transaction.id).pdf")
            try pdfData.write(to: pdfPath)
            
            // Share PDF
            await MainActor.run {
                let activityVC = UIActivityViewController(activityItems: [pdfPath], applicationActivities: nil)
                if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                   let rootViewController = windowScene.windows.first?.rootViewController {
                    rootViewController.present(activityVC, animated: true)
                }
            }
        } catch {
            print("Error downloading PDF: \(error)")
        }
    }
}
