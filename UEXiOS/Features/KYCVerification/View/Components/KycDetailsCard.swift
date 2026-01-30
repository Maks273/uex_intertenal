//
//  KycDetailsCard.swift
//  UEXiOS
//
//  Created by Maks Paidych on 2026-01-30.
//

import SwiftUI

struct KycDetailsCard: View {
    let rows: [(String, String)]
    private let footer: AnyView?

    init(rows: [(String, String)]) {
        self.rows = rows
        self.footer = nil
    }

    init(rows: [(String, String)], @ViewBuilder footer: () -> some View) {
        self.rows = rows
        self.footer = AnyView(footer())
    }

    var body: some View {
        VStack(spacing: 0) {
            ForEach(rows.indices, id: \.self) { index in
                let row = rows[index]
                HStack {
                    Text(row.0)
                        .customFont(font: .robotoBold, size: .headline)
                        .foregroundStyle(.primaryText)
                    Spacer()
                    Text(row.1.isEmpty ? "—" : row.1)
                        .customFont(font: .robotoRegular, size: .headline)
                        .foregroundStyle(.primaryText)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)

                if index != rows.indices.last {
                    Divider()
                        .background(Color.primaryGreenBorder.opacity(0.1))
                        .padding(.horizontal, 16)
                }
            }

            if let footer {
                if !rows.isEmpty {
                    Divider()
                        .background(Color.primaryGreenBorder.opacity(0.1))
                        .padding(.horizontal, 16)
                }
                footer
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
            }
        }
        .background(Image(.background3Ic))
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .overlay {
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.primaryGreenBorder.opacity(0.1), lineWidth: 1)
        }
    }
}

#Preview("KYC Details Rows") {
    KycDetailsCard(rows: [
        ("Identity Type", "National ID"),
        ("Identity Number", "12345678"),
    ])
    .padding()
    .background(Color.primaryBackground)
}

#Preview("KYC Details With Footer") {
    KycDetailsCard(rows: [
        ("Identity Type", "National ID"),
        ("Identity Number", "12345678"),
    ]) {
        KycDocumentFileRow(title: "Photo the document:", fileName: "IMG 1234.jpeg")
    }
    .padding()
    .background(Color.primaryBackground)
}
