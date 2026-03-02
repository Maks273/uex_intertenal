//
//  TransactionPDFManager.swift
//  UEXiOS
//
//  Generates and presents transaction PDFs using TPPDF (no external links).
//

import Foundation
import UIKit
import TPPDF

/// Lightweight model for PDF generation (used by TransactionPDFManager).
struct TxModel {
    let uuid: String
    let createdAt: String
    let currencyCode: String
    let status: String
    let total: String
}

// MARK: - Transaction → TxModel

extension Transaction {
    func toTxModel() -> TxModel {
        TxModel(
            uuid: uuid,
            createdAt: createdAt,
            currencyCode: currency.code,
            status: status,
            total: total
        )
    }
}

extension TransactionDetails {
    func toTxModel() -> TxModel {
        TxModel(
            uuid: uuid,
            createdAt: createdAt,
            currencyCode: currency.code,
            status: status,
            total: total
        )
    }
}

enum TransactionPDFManager {

    // MARK: - Styles (aligned with Web react-pdf: page padding 40, Helvetica, #000718 / #6D727D / #EEF0F4)
    private static let colorPrimary = UIColor(red: 0x00/255, green: 0x07/255, blue: 0x18/255, alpha: 1)
    private static let colorSecondary = UIColor(red: 0x6D/255, green: 0x72/255, blue: 0x7D/255, alpha: 1)
    private static let colorBorder = UIColor(red: 0xEE/255, green: 0xF0/255, blue: 0xF4/255, alpha: 1)

    /// Generates a transaction PDF matching Web layout (fonts, sizes, colors from react-pdf). Returns temp file URL or nil.
    static func generateTransactionPDF(
        tx: TxModel,
        metadata: [(title: String, value: String)] = [],
        logoBase64: String = ""
    ) -> URL? {
        let document = PDFDocument(format: .a4)
        document.layout.margin = UIEdgeInsets(top: 40, left: 40, bottom: 50, right: 40)

        // —— Header: company left (10pt bold / 10pt gray), logo right 98×35 ——
        document.set(.headerLeft, font: UIFont(name: "Helvetica-Bold", size: 10) ?? .boldSystemFont(ofSize: 10))
        document.set(.headerLeft, textColor: colorPrimary)
        document.add(.headerLeft, text: "UEX Capital Corp")
        document.resetFont(.headerLeft)
        document.set(.headerLeft, font: UIFont(name: "Helvetica", size: 10) ?? .systemFont(ofSize: 10))
        document.set(.headerLeft, textColor: colorSecondary)
        document.add(.headerLeft, text: "30 N Gould St #51101")
        document.add(.headerLeft, text: "Sheridan, WY, 82801, USA")
        document.resetTextColor(.headerLeft)
        let logoName = "uex-us-light-pdf"
        if let logoImage = (UIImage(named: logoName) ?? UIImage(named: "uex-us-light-x2"))?.withRenderingMode(.alwaysOriginal) {
            let pdfImage = PDFImage(
                image: logoImage,
                size: CGSize(width: 98, height: 35),
                sizeFit: .widthHeight
            )
            document.add(.headerRight, image: pdfImage)
        }

        document.add(space: 30)
        document.set(.contentCenter, font: UIFont(name: "Helvetica-Bold", size: 25) ?? .boldSystemFont(ofSize: 25))
        document.set(.contentCenter, textColor: colorPrimary)
        document.add(.contentCenter, text: "Transaction Details")
        document.add(space: 20)
        document.resetFont(.contentCenter)
        document.resetTextColor(.contentCenter)

        // —— Details table: Helvetica 14pt, color #000718, row border #EEF0F4 ——
        let transactionType = metadata.first(where: { $0.title == "Transaction Type" })?.value ?? "—"
        let paymentMethod = metadata.first(where: { $0.title == "Payment Method" })?.value ?? "—"
        let transactionFeeRaw = metadata.first(where: { $0.title == "Transaction Fee" })?.value ?? "—"
        let transactionFee: String = (transactionFeeRaw != "—")
            ? transactionFeeRaw.formattedDecimal(precision: 8, usesGroupingSeparator: false, style: .trimZeros)
            : "—"
        let totalFormatted = tx.total.formattedDecimal(precision: 8, usesGroupingSeparator: false, style: .trimZeros)

        let rows: [(String, String)] = [
            ("Transaction ID", tx.uuid),
            ("Transaction Date", tx.createdAt),
            ("Transaction Type", transactionType),
            ("Payment Method", paymentMethod),
            ("Currency", tx.currencyCode),
            ("Status", tx.status),
        ]
        var table = PDFTable(rows: rows.count, columns: 2)
        table.widths = [0.42, 0.58]

        let cellFont = UIFont(name: "Helvetica", size: 14) ?? .systemFont(ofSize: 14)
        let noLine = PDFLineStyle(type: .none, color: .clear, width: 0)
        let bottomLine = PDFLineStyle(type: .full, color: colorBorder, width: 1)
        let cellStyle = PDFTableCellStyle(
            colors: (fill: .white, text: colorPrimary),
            borders: PDFTableCellBorders(left: noLine, top: noLine, right: noLine, bottom: bottomLine),
            font: cellFont
        )

        for (i, row) in rows.enumerated() {
            table[i, 0].content = try? PDFTableContent(content: row.0)
            table[i, 1].content = try? PDFTableContent(content: row.1)
            table[i, 0].alignment = .topLeft
            table[i, 1].alignment = .topRight
            table[i, 0].style = cellStyle
            table[i, 1].style = cellStyle
        }
        let tableStyle = PDFTableStyle()
        tableStyle.outline = PDFLineStyle(type: .none, color: .clear, width: 0)
        table.style = tableStyle
        document.add(table: table)

        // —— Transaction Fee & Total Amount: блок справа (marginTop 15), total 16pt bold, border #000718 ——
        document.add(space: 15)
        let rightIndent: CGFloat = 180
        document.set(indent: rightIndent, left: true)
        var summaryTable = PDFTable(rows: 2, columns: 2)
        summaryTable.widths = [0.55, 0.45]
        let summaryCellStyle = PDFTableCellStyle(
            colors: (fill: .white, text: colorPrimary),
            borders: PDFTableCellBorders(left: noLine, top: noLine, right: noLine, bottom: bottomLine),
            font: cellFont
        )
        let totalBorderLine = PDFLineStyle(type: .full, color: colorPrimary, width: 1)
        let summaryTotalStyle = PDFTableCellStyle(
            colors: (fill: .white, text: colorPrimary),
            borders: PDFTableCellBorders(left: noLine, top: totalBorderLine, right: noLine, bottom: totalBorderLine),
            font: UIFont(name: "Helvetica-Bold", size: 16) ?? .boldSystemFont(ofSize: 16)
        )
        summaryTable[0, 0].content = try? PDFTableContent(content: "Transaction Fee")
        summaryTable[0, 1].content = try? PDFTableContent(content: transactionFee)
        summaryTable[0, 0].alignment = .topLeft
        summaryTable[0, 1].alignment = .topRight
        summaryTable[0, 0].style = summaryCellStyle
        summaryTable[0, 1].style = summaryCellStyle
        summaryTable[1, 0].content = try? PDFTableContent(content: "Total Amount")
        summaryTable[1, 1].content = try? PDFTableContent(content: "\(totalFormatted) \(tx.currencyCode)")
        summaryTable[1, 0].alignment = .topLeft
        summaryTable[1, 1].alignment = .topRight
        summaryTable[1, 0].style = summaryTotalStyle
        summaryTable[1, 1].style = summaryTotalStyle
        summaryTable.style = tableStyle
        document.add(table: summaryTable)
        document.set(indent: 0, left: true)

        // —— Footer: 10pt, color #6D727D, padding ~50 ——
        document.set(.footerLeft, font: UIFont(name: "Helvetica", size: 10) ?? .systemFont(ofSize: 10))
        document.set(.footerLeft, textColor: colorSecondary)
        document.add(.footerLeft, text: tx.createdAt)
        document.set(.footerRight, font: UIFont(name: "Helvetica", size: 10) ?? .systemFont(ofSize: 10))
        document.set(.footerRight, textColor: colorSecondary)
        document.add(.footerRight, text: "ID: \(tx.uuid)")

        let generator = PDFGenerator(document: document)
        let fileName = "transaction_\(tx.uuid.replacingOccurrences(of: "/", with: "_")).pdf"
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(fileName)

        do {
            try generator.generate(to: url)
            return url
        } catch {
            return nil
        }
    }

    /// Presents the PDF share sheet. Call from main thread.
    /// Copies PDF to Documents/Inbox so the share sheet can access it (avoids tmp file provider errors).
    /// Presents from the topmost view controller so it works when ReceiptPDFView is inside a fullScreenCover.
    static func presentPDF(url: URL) {
        // Copy to Documents/Inbox so share extensions can access the file (tmp often causes "error fetching item").
        let inbox = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("Inbox", isDirectory: true)
        try? FileManager.default.createDirectory(at: inbox, withIntermediateDirectories: true)
        let shareURL = inbox.appendingPathComponent(url.lastPathComponent)
        try? FileManager.default.removeItem(at: shareURL)
        guard (try? FileManager.default.copyItem(at: url, to: shareURL)) != nil else {
            presentActivityWithURL(url)
            return
        }

        presentActivityWithURL(shareURL)
    }

    private static func presentActivityWithURL(_ url: URL) {
        let activityVC = UIActivityViewController(activityItems: [url], applicationActivities: nil)
        // Present from the topmost VC (e.g. the fullScreenCover hosting ReceiptPDFView), not root, to avoid "already presenting".
        var top = topViewController()
        if top == nil {
            let window = UIApplication.shared.connectedScenes
                .compactMap { $0 as? UIWindowScene }
                .first { $0.activationState == .foregroundActive }?
                .windows.first { $0.isKeyWindow }
            top = window?.rootViewController
        }
        guard let presenter = top else { return }
        if let popover = activityVC.popoverPresentationController {
            popover.sourceView = presenter.view
            popover.sourceRect = CGRect(x: presenter.view.bounds.midX, y: presenter.view.bounds.midY, width: 0, height: 0)
            popover.permittedArrowDirections = []
        }
        presenter.present(activityVC, animated: true)
    }

    private static func topViewController() -> UIViewController? {
        let window = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first { $0.activationState == .foregroundActive }?
            .windows.first { $0.isKeyWindow }
        var vc = window?.rootViewController
        while let presented = vc?.presentedViewController {
            vc = presented
        }
        return vc
    }

    /// Generates PDF for the given tx + metadata and presents it. No-op if generation fails.
    static func generateAndPresent(tx: TxModel, metadata: [(title: String, value: String)] = [], logoBase64: String = "") {
        guard let url = generateTransactionPDF(tx: tx, metadata: metadata, logoBase64: logoBase64) else { return }
        presentPDF(url: url)
    }
}
