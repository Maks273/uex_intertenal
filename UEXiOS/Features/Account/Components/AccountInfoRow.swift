//
//  AccountInfoRow.swift
//  UEXiOS
//
//  Created by Maks Paidych on 2026-01-30.
//

import SwiftUI


struct AccountInfoRow: View {
    let title: String
    let value: String?
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                Text(title)
                    .customFont(font: .robotoBold, size: .body)
                    .foregroundStyle(.primaryText)

                Spacer()

                if let value, !value.isEmpty {
                    Text(value)
                        .customFont(font: .robotoRegular, size: .body)
                        .foregroundStyle(.primaryText)
                }

                Image(.arrowForwardIc)
                    .renderingMode(.template)
                    .foregroundStyle(.primaryText)
            }
            .padding(15)
            .background(Color.white.opacity(0.08))
            .clipShape(RoundedRectangle(cornerRadius: 15))
            .overlay {
                RoundedRectangle(cornerRadius: 15)
                    .stroke(Color.primaryGreenBorder.opacity(0.1), lineWidth: 1)
            }
        }
    }
}

#Preview("AccountInfoRow") {
    AccountInfoRow(title: "Country", value: "United States") {}
        .padding()
        .background(Color.primaryBackground)
}
