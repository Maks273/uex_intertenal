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
    @Published var showPDFSuccessAlert: Bool = false
    @Published var showPDFErrorAlert: Bool = false
    @Published var showPDFOpenInBrowserAlert: Bool = false
    @Published var pdfErrorMessage: String?
    @Published var pdfSuccessMessage: String = "Transaction PDF has been downloaded successfully."
    
    var pdfWebURL: URL? {
        let baseWebUrl = Constants.environment == .DEBUG 
            ? "https://stage-copr-qtech.site" 
            : "https://uex.us"
        return URL(string: "\(baseWebUrl)/v2/transactions/\(transaction.id)/pdf")
    }
    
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
            
            // Check if PDF data is not empty
            print("TransactionDetailsViewModel: PDF data size: \(pdfData.count) bytes")
            guard !pdfData.isEmpty else {
                print("TransactionDetailsViewModel: PDF data is empty!")
                await MainActor.run {
                    pdfErrorMessage = "PDF file is empty. Please try again later."
                    showPDFErrorAlert = true
                }
                return
            }
            
            // Verify PDF header (should start with %PDF)
            let pdfHeader = String(data: pdfData.prefix(4), encoding: .ascii) ?? ""
            print("TransactionDetailsViewModel: PDF header: \(pdfHeader)")
            guard pdfHeader.hasPrefix("%PDF") else {
                print("TransactionDetailsViewModel: Invalid PDF format! Header: \(pdfHeader)")
                await MainActor.run {
                    pdfErrorMessage = "Invalid PDF file format. Please try again later."
                    showPDFErrorAlert = true
                }
                return
            }
            
            // Save PDF to documents directory
            let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            let pdfPath = documentsPath.appendingPathComponent("transaction_\(transaction.id).pdf")
            try pdfData.write(to: pdfPath)
            
            // Verify file was saved correctly
            guard FileManager.default.fileExists(atPath: pdfPath.path) else {
                await MainActor.run {
                    pdfErrorMessage = "Failed to save PDF file. Please try again."
                    showPDFErrorAlert = true
                }
                return
            }
            
            // Share PDF using UIActivityViewController
            await MainActor.run {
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
                            self.pdfSuccessMessage = "File has been sent successfully."
                        } else if activityType == .saveToCameraRoll || activityType.rawValue.lowercased().contains("save") {
                            // User saved the file
                            self.pdfSuccessMessage = "Transaction PDF has been saved successfully."
                        } else {
                            // User completed some other action (like copy, print, etc.)
                            // For actions like "Save to Files" or "Copy", show download message
                            self.pdfSuccessMessage = "Transaction PDF has been downloaded successfully."
                        }
                    } else {
                        // No activity type specified, but completed - assume download
                        self.pdfSuccessMessage = "Transaction PDF has been downloaded successfully."
                    }
                    
                    // Show alert after a small delay to ensure share sheet is fully dismissed
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                        self.showPDFSuccessAlert = true
                    }
                }
                
                if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                   let rootViewController = windowScene.windows.first?.rootViewController {
                    rootViewController.present(activityVC, animated: true)
                } else {
                    // If we can't present the share sheet, still show success
                    self.pdfSuccessMessage = "Transaction PDF has been downloaded successfully."
                    self.showPDFSuccessAlert = true
                }
            }
        } catch {
            print("Error downloading PDF: \(error)")
            await MainActor.run {
                // Extract error message
                if let apiError = error as? APIError {
                    let statusCode = apiError.statusCode ?? 0
                    if statusCode == 404 {
                        // PDF not available via API, offer to open in browser
                        showPDFOpenInBrowserAlert = true
                    } else {
                        pdfErrorMessage = "Failed to download PDF: \(apiError.errorMessage). Would you like to open it in browser instead?"
                        showPDFErrorAlert = true
                    }
                } else {
                    pdfErrorMessage = "Failed to download PDF: \(error.localizedDescription). Would you like to open it in browser instead?"
                    showPDFErrorAlert = true
                }
            }
        }
    }
    
    func openPDFInBrowser() {
        guard let url = pdfWebURL else {
            pdfErrorMessage = "Unable to open PDF in browser. Invalid URL."
            showPDFErrorAlert = true
            return
        }
        
        if UIApplication.shared.canOpenURL(url) {
            UIApplication.shared.open(url)
        } else {
            pdfErrorMessage = "Unable to open PDF in browser."
            showPDFErrorAlert = true
        }
    }
}
