//
//  AccountStatusPillView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 2026-01-30.
//

import SwiftUI


struct AccountStatusPillView: View {
    let title: String
    let isActive: Bool

    var body: some View {
        HStack(spacing: 5) {
            if isActive {
                Spacer()
            }
            Image(systemName: isActive ? "checkmark.circle.fill" : "exclamationmark.circle.fill")
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(isActive ? .primaryGreen : .white)

            Text(title)
                .customFont(font: .robotoBold, size: .body)
                .foregroundStyle(.primaryText)

                Spacer()
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 7.5)
        .background(Color.white.opacity(0.08))
        .clipShape(Capsule())
        .overlay {
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.white.opacity(0.1), lineWidth: 1)
        }
    }
}

#Preview("AccountStatusPillView") {
    HStack(spacing: 12) {
        AccountStatusPillView(title: "KYC Verified", isActive: true)
        AccountStatusPillView(title: "2FA", isActive: false)
    }
    .padding()
    .background(Color.primaryBackground)
}
