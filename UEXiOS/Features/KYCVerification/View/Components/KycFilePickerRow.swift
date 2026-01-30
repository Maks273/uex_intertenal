//
//  KycFilePickerRow.swift
//  UEXiOS
//
//  Created by Maks Paidych on 2026-01-30.
//

import SwiftUI

struct KycFilePickerRow: View {
    let title: String
    let fileName: String
    let onAddFile: () -> Void
    var emptyTitle: String = "File not selected"

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .customFont(font: .robotoBold, size: .body)
                .foregroundStyle(.primaryText)
                .padding(.leading, 20)

            HStack(spacing: 12) {
                Text(fileName.isEmpty ? emptyTitle : fileName)
                    .customFont(font: .robotoRegular, size: .footnote)
                    .foregroundStyle(fileName.isEmpty ? .secondaryText : .primaryText)
                    .lineLimit(1)
                    .truncationMode(.middle)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 11.5)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .background(Color.primaryBackground)
                    .clipShape(Capsule())
                    .overlay {
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(Color.white.opacity(0.1), lineWidth: 1)
                    }

                Button(action: onAddFile) {
                    HStack(spacing: 6) {
                        Text("+ Add file")
                            .customFont(font: .robotoBold, size: .headline)
                            .foregroundStyle(.black)
                    }
                    .foregroundStyle(.primaryText)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 10)
                    .background(Color.primaryBlue)
                    .clipShape(Capsule())
                }
            }
        }
    }
}

#Preview {
    KycFilePickerRow(title: "Add a photo to the document:", fileName: "IMG 1234.jpg") {}
        .padding()
        .background(Color.primaryBackground)
}
