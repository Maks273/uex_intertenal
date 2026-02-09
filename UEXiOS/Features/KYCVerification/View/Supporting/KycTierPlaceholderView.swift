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
            Text("This section will be available soon.")
                .customFont(font: .robotoRegular, size: .footnote)
                .foregroundStyle(.secondaryText)
                .multilineTextAlignment(.center)
        }
        .padding(.vertical, 16)
    }
}

#Preview {
    KycTierPlaceholderView()
        .padding()
        .background(Color.primaryBackground)
}
