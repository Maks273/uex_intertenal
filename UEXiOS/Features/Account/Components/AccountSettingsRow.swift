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
    let hideArrow: Bool
    let onTap: () -> Void
    
    init(
        title: String,
        value: String? = nil,
        hideArrow: Bool = false,
        onTap: @escaping () -> Void
    ) {
        self.title = title
        self.value = value
        self.hideArrow = hideArrow
        self.onTap = onTap
    }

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

                if !hideArrow {
                    Image(.arrowForwardIc)
                        .renderingMode(.template)
                        .foregroundStyle(.primaryText)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 15)
            .background(Color.white.opacity(0.08))
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay {
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.primaryGreenBorder, lineWidth: 1)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

#Preview("AccountSettingsRow") {
    AccountSettingsRow(title: "Email", value: "al***@****", hideArrow: true) {}
        .padding()
        .background(Color.primaryBackground)
}
