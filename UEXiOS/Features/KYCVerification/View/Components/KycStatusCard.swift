//
//  KycStatusCard.swift
//  UEXiOS
//
//  Created by Maks Paidych on 2026-01-30.
//

import SwiftUI

struct KycStatusCard: View {
    let status: KycStatus

    var body: some View {
        HStack(spacing: 12) {
            Image(uiImage: status.icon)
                .foregroundStyle(status.iconColor)

            VStack(alignment: .leading, spacing: 4) {
                Text(status.title)
                    .customFont(font: .robotoBold, size: .body)
                    .foregroundStyle(.primaryText)

                Text(status.subtitle)
                    .customFont(font: .robotoRegular, size: .footnote)
                    .foregroundStyle(.secondaryText)
            }
            Spacer()
        }
        .frame(maxWidth: .infinity)
        .padding(16)
        .background(Color.white.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .overlay {
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.primaryGreenBorder.opacity(0.1), lineWidth: 1)
        }
    }
}

#Preview("KYC Status Card") {
    VStack(spacing: 12) {
        KycStatusCard(status: .pending)
        KycStatusCard(status: .verified)
        KycStatusCard(status: .rejected)
    }
    .padding()
    .background(Color.primaryBackground)
}
