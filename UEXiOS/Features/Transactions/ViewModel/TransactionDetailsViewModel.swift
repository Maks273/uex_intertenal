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
        let baseWebUrl = Constants.environment == .DEBUG
            ? "https://stage-copr-qtech.site"
            : "https://uex.us"
        return URL(string: "\(baseWebUrl)/v2/transactions/\(transaction.id)/pdf")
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
    
    func downloadPDF() async {
        do {
            let pdfData = try await api.downloadTransactionPDF(id: transaction.id)
            let pdfPath = try await preparePDFFile(from: pdfData, transactionId: transaction.id)
            
            // Share PDF using UIActivityViewController
            let activityVC = UIActivityViewController(activityItems: [pdfPath], applicationActivities: nil)
            
            // Configure for iPad
            if let popover = activityVC.popoverPresentationController {
                if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                   let window = windowScene.windows.first {
                    popover.sourceView = window
                    popover.sourceRect = CGRect(x: window.bounds.midX, y: window.bounds.midY, width: 0, height: 0)
                    popover.permittedArrowDirections = []
                }
            }
            
            // Set completion handler to detect if user shared the file
            activityVC.completionWithItemsHandler = { [weak self] activityType, completed, returnedItems, error in
                guard let self = self else { return }
                
                // Only show alert if user completed an action (not if they cancelled)
                guard completed else {
                    // User cancelled - don't show any alert
                    return
                }
                
                // Check activity types that indicate sharing/sending
                let sharingActivityTypes: [UIActivity.ActivityType] = [
                    .mail, .message, .postToFacebook, .postToTwitter, .postToWeibo,
                    .postToFlickr, .postToVimeo, .postToTencentWeibo, .airDrop
                ]
                
                // Check if it's a sharing activity
                if let activityType = activityType {
                    if sharingActivityTypes.contains(activityType) || activityType.rawValue.lowercased().contains("share") || activityType.rawValue.lowercased().contains("message") {
                        // User shared/sent the file
                        ToastManager.shared.show(type: .success, message: "File has been sent successfully.")
                    } else if activityType == .saveToCameraRoll || activityType.rawValue.lowercased().contains("save") {
                        // User saved the file
                        ToastManager.shared.show(type: .success, message: "Transaction PDF has been saved successfully.")
                    } else {
                        // User completed some other action (like copy, print, etc.)
                        ToastManager.shared.show(type: .success, message: "Transaction PDF has been downloaded successfully.")
                    }
                } else {
                    ToastManager.shared.show(type: .success, message: "Transaction PDF has been downloaded successfully.")
                }
            }
            
            if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
               let rootViewController = windowScene.windows.first?.rootViewController {
                rootViewController.present(activityVC, animated: true)
            } else {
                ToastManager.shared.show(type: .success, message: "Transaction PDF has been downloaded successfully.")
            }
        } catch {
            print("Error downloading PDF: \(error)")
            handlePDFError(error)
        }
    }

    private func handlePDFError(_ error: Error) {
        let nsError = error as NSError
        
        if nsError.domain == "TransactionDetailsViewModel" {
            ToastManager.shared.show(type: .error, message: nsError.localizedDescription)
        } else if let apiError = error as? APIError {
            let statusCode = apiError.statusCode ?? 0
            if statusCode == 404 {
                // PDF not available via API
                Task {
                    await showOpenInBrowserPrompt()
                }
            } else {
                ToastManager.shared.show(type: .error, message: "Failed to download PDF: \(apiError.errorMessage)")
            }
        } else {
            ToastManager.shared.show(type: .error, message: "Failed to download PDF: \(error.localizedDescription)")
        }
    }
    
    private func showOpenInBrowserPrompt() async {
        ToastManager.shared.show(type: .info, message: "PDF is not available for download. Opening in browser...")
        try? await Task.sleep(nanoseconds: 500_000_000)
        openPDFInBrowser()
    }

    private func preparePDFFile(from data: Data, transactionId: Int) async throws -> URL {
        try await Task.detached(priority: .utility) {
            // Check if PDF data is not empty
            guard !data.isEmpty else {
                throw NSError(domain: "TransactionDetailsViewModel", code: -1, userInfo: [NSLocalizedDescriptionKey: "PDF file is empty. Please try again later."])
            }
            
            // Verify PDF header (should start with %PDF)
            let pdfHeader = String(data: data.prefix(4), encoding: .ascii) ?? ""
            guard pdfHeader.hasPrefix("%PDF") else {
                throw NSError(domain: "TransactionDetailsViewModel", code: -2, userInfo: [NSLocalizedDescriptionKey: "Invalid PDF file format. Please try again later."])
            }
            
            // Save PDF to documents directory
            let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            let pdfPath = documentsPath.appendingPathComponent("transaction_\(transactionId).pdf")
            try data.write(to: pdfPath, options: [.atomic])
            
            // Verify file was saved correctly
            guard FileManager.default.fileExists(atPath: pdfPath.path) else {
                throw NSError(domain: "TransactionDetailsViewModel", code: -3, userInfo: [NSLocalizedDescriptionKey: "Failed to save PDF file. Please try again."])
            }
            
            return pdfPath
        }.value
    }
    
    func openPDFInBrowser() {
        guard let url = pdfWebURL else {
            ToastManager.shared.show(type: .error, message: "Unable to open PDF in browser. Invalid URL.")
            return
        }
        
        if UIApplication.shared.canOpenURL(url) {
            UIApplication.shared.open(url)
        } else {
            ToastManager.shared.show(type: .error, message: "Unable to open PDF in browser.")
        }
    }
}
