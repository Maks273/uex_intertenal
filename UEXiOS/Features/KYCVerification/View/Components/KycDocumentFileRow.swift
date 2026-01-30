//
//  KycDocumentFileRow.swift
//  UEXiOS
//
//  Created by Maks Paidych on 2026-01-30.
//

import SwiftUI

struct KycDocumentFileRow: View {
    let title: String
    let fileName: String
    var usesCardBackground: Bool = false
    var verticalPadding: CGFloat? = nil
    var horizontalPadding: CGFloat? = nil

    var body: some View {
        let content = VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .customFont(font: .robotoBold, size: .headline)
                .foregroundStyle(.primaryText)

            HStack(spacing: 10) {
                Text(fileName)
                    .customFont(font: .robotoRegular, size: .footnote)
                    .foregroundStyle(.primaryText)
                    .lineLimit(1)
                    .truncationMode(.middle)

                Image(.downloadIc)
                    
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16.5)
            .padding(.horizontal, 16)
            .background(Color.primaryBackground)
            .clipShape(Capsule())
            .overlay {
                Capsule()
                    .stroke(Color.white.opacity(0.12), lineWidth: 1)
            }
            .overlay {
                Capsule()
                    .stroke(Color.white.opacity(0.08), lineWidth: 1)
                    .padding(4)
            }
        }

        if usesCardBackground {
            content
                .padding(.vertical, verticalPadding)
                .padding(.horizontal, horizontalPadding)
                .background(Image(.background3Ic))
                .clipShape(RoundedRectangle(cornerRadius: 20))
                .overlay {
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(Color.primaryGreenBorder.opacity(0.1), lineWidth: 1)
                }
        } else {
            content
        }
    }
}

#Preview("Document Row") {
    KycDocumentFileRow(title: "Photo the document:", fileName: "IMG 1234.jpeg")
        .padding()
        .background(Color.primaryBackground)
}

#Preview("Document Row Card") {
    KycDocumentFileRow(
        title: "Photo the document:",
        fileName: "IMG 1234.jpeg",
        usesCardBackground: true,
        verticalPadding: 25,
        horizontalPadding: 35
    )
        .padding()
        .background(Color.primaryBackground)
}
