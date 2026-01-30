//
//  AccountToggleRow.swift
//  UEXiOS
//
//  Created by Maks Paidych on 2026-01-30.
//

import SwiftUI


struct AccountToggleRow: View {
    let title: String
    @Binding var isOn: Bool

    var body: some View {
        HStack(spacing: 10) {
            Text(title)
                .customFont(font: .robotoBold, size: .headline)
                .foregroundStyle(.primaryText)

            Spacer()

            Toggle("", isOn: $isOn)
                .toggleStyle(AccountSwitchToggleStyle())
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
}

private struct AccountToggleRowPreview: View {
    @State private var isOn = true

    var body: some View {
        AccountToggleRow(title: "2-factor Authentication", isOn: $isOn)
            .padding()
            .background(Color.primaryBackground)
    }
}

#Preview("AccountToggleRow") {
    AccountToggleRowPreview()
}
