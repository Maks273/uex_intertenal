//
//  DepositWebView.swift
//  UEXiOS
//

import SwiftUI

struct DepositWebView: View {
    @EnvironmentObject var router: Router

    var body: some View {
        AuthWebView(
            title: "Deposit Confirmation",
            path: "deposit",
            additionalQueryItems: [URLQueryItem(name: "allowed_features", value: "deposit_cash")]
        )
    }
}

/// Full-screen WebView for deposit confirmation (loads confirm_url from API). Back button calls onDone (e.g. dismiss and navigate to Complete).
struct DepositConfirmWebView: View {
    let url: URL
    let onDone: () -> Void

    private var request: URLRequest? {
        guard let token = KeychainManager.shared.getAccessToken(), !token.isEmpty else { return nil }
        var req = URLRequest(url: url)
        req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        return req
    }

    var body: some View {
        ZStack {
            Image(.background2Ic)
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()

            VStack(spacing: 0) {
                UexNavigationView(title: "Deposit") {
                    onDone()
                }
                .padding(.top, 35)
                .padding(.horizontal, 23)

                if let request {
                    AuthWebViewContent(request: request)
                        .padding(.top, 8)
                } else {
                    ContentUnavailableView(
                        "Unable to load",
                        systemImage: "exclamationmark.triangle",
                        description: Text("Please sign in again and try again.")
                    )
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
        }
        .navigationBarHidden(true)
    }
}

#Preview {
    DepositWebView()
        .environmentObject(Router())
}
