//
//  ReceiptPDFView.swift
//  UEXiOS
//
//  Receipt screen: header, PDF preview, bottom share button.
//

import SwiftUI
import PDFKit

/// Identifiable wrapper for presenting receipt screen via fullScreenCover(item:).
struct ReceiptPDFItem: Identifiable {
    let id = UUID()
    let url: URL
}

struct ReceiptPDFView: View {
    let url: URL
    var onDismiss: () -> Void = {}

    var body: some View {
        ZStack(alignment: .top) {
            Color.primaryBackground
                .ignoresSafeArea()

            VStack(spacing: 0) {
                headerView
                pdfPreviewView
                shareButton
            }
        }
        .navigationBarHidden(true)
    }

    private var headerView: some View {
        UexNavigationView(title: NSLocalizedString("Receipt", comment: "Receipt screen title")) {
            onDismiss()
        }
        .padding(.horizontal, 23)
        .padding(.top, 8)
        .padding(.bottom, 12)
    }

    private var pdfPreviewView: some View {
        PDFKitView(url: url)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .shadow(color: .black.opacity(0.2), radius: 8, x: 0, y: 4)
            .padding(.horizontal, 20)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var shareButton: some View {
        Button {
            TransactionPDFManager.presentPDF(url: url)
        } label: {
            Text(NSLocalizedString("Share receipt", comment: "Share receipt button"))
                .customFont(font: .robotoBold, size: .headline)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
        }
        .background(.primaryDarkBlue)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .padding(.horizontal, 20)
        .padding(.top, 16)
        .padding(.bottom, 34)
    }
}

// MARK: - PDFKit preview

private struct PDFKitView: UIViewRepresentable {
    let url: URL

    func makeUIView(context: Context) -> PDFView {
        let pdfView = PDFView()
        pdfView.autoScales = true
        pdfView.displayMode = .singlePageContinuous
        pdfView.displayDirection = .vertical
        pdfView.backgroundColor = .white
        if let document = PDFDocument(url: url) {
            pdfView.document = document
        }
        return pdfView
    }

    func updateUIView(_ pdfView: PDFView, context: Context) {
        if pdfView.document == nil, let document = PDFDocument(url: url) {
            pdfView.document = document
        }
    }
}

#Preview {
    ReceiptPDFView(url: URL(string: "https://stage-copr-qtech.site/v2/transactions/11216/pdf")!) {
        
    }
}
