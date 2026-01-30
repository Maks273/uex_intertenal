//
//  KycTierPlaceholderView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 2026-01-30.
//

import SwiftUI

struct KycTierPlaceholderView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("KYC Tier 2")
                .customFont(font: .robotoBold, size: .headline)
                .foregroundStyle(.primaryText)
            Text("This section will be available soon.")
                .customFont(font: .robotoRegular, size: .footnote)
                .foregroundStyle(.secondaryText)
        }
        .padding(.vertical, 16)
    }
}

#Preview {
    KycTierPlaceholderView()
        .padding()
        .background(Color.primaryBackground)
}
