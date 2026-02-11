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
    var onTap: (() -> Void)? = nil

    var body: some View {
        let content = HStack(spacing: 5) {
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

            if onTap != nil {
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(.primaryText.opacity(0.7))
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 7.5)
        .background(Color.white.opacity(0.08))
        .clipShape(Capsule())
        .overlay {
            Capsule()
                .stroke(Color.white.opacity(0.1), lineWidth: 1)
        }

        if let onTap {
            Button(action: onTap) {
                content
                    .frame(maxWidth: .infinity)
                    .contentShape(Capsule())
            }
            .buttonStyle(.plain)
        } else {
            content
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
