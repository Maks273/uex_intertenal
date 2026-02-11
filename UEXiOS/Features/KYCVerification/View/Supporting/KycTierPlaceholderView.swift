//
//  KycTierPlaceholderView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 2026-01-30.
//
//

import SwiftUI

struct KycTierPlaceholderView: View {
    var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 100)
            Text("This section will be available soon.")
                .customFont(font: .robotoRegular, size: .footnote)
                .foregroundStyle(.secondaryText)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
            Spacer(minLength: 100)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview {
    KycTierPlaceholderView()
        .padding()
        .background(Color.primaryBackground)
}
