//
//  AccountSectionHeaderView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 2026-01-30.
//

import SwiftUI


struct AccountSectionHeaderView: View {
    let title: String

    var body: some View {
        Text(title)
            .customFont(font: .robotoBold, size: .headline)
            .foregroundStyle(.primaryText)
            .padding(.horizontal, 4)
    }
}

#Preview("AccountSectionHeaderView") {
    AccountSectionHeaderView(title: "Security")
        .padding()
        .background(Color.primaryBackground)
}
