//
//  DepositWebView.swift
//  UEXiOS
//

import SwiftUI

struct DepositWebView: View {
    @EnvironmentObject var router: Router

    var body: some View {
        AuthWebView(
            title: "Deposit",
            path: "deposit",
            additionalQueryItems: [URLQueryItem(name: "allowed_features", value: "deposit_cash")]
        )
    }
}

#Preview {
    DepositWebView()
        .environmentObject(Router())
}
