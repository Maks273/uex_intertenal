//
//  AccountSettingsRow.swift
//  UEXiOS
//
//  Created by Maks Paidych on 2026-01-30.
//

import SwiftUI

struct AccountSettingsRow: View {
    let title: String
    let value: String?
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 10) {
                Text(title)
                    .customFont(font: .robotoBold, size: .headline)
                    .foregroundStyle(.primaryText)

                Spacer()

                if let value, !value.isEmpty {
                    Text(value)
                        .customFont(font: .robotoRegular, size: .headline)
                        .foregroundStyle(.primaryText)
                }

                Image(.arrowForwardIc)
                    .renderingMode(.template)
                    .foregroundStyle(.primaryText)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 15)
            .background(Color.white.opacity(0.08))
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay {
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.primaryGreenBorder.opacity(0.1), lineWidth: 1)
            }
        }
        .buttonStyle(.plain)
    }
}

#Preview("AccountSettingsRow") {
    AccountSettingsRow(title: "Email", value: "al***@****") {}
        .padding()
        .background(Color.primaryBackground)
}
