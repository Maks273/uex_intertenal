//
//  DepositWebView.swift
//  UEXiOS
//

import SwiftUI
import WebKit

private enum DepositWebConstants {
    static var webBaseUrl: String {
        Constants.environment == .DEBUG
            ? "https://stage-copr-qtech.site"
            : "https://uex.us"
    }
}

struct DepositWebView: View {
    @EnvironmentObject var router: Router

    private var depositRequest: URLRequest? {
        guard let token = KeychainManager.shared.getAccessToken(), !token.isEmpty else {
            return nil
        }
        var components = URLComponents(string: "\(DepositWebConstants.webBaseUrl)/deposit")
        components?.queryItems = [
            URLQueryItem(name: "auth", value: "jwt"),
            URLQueryItem(name: "token", value: token),
            URLQueryItem(name: "allowed_features", value: "deposit_cash")
        ]
        guard let url = components?.url else { return nil }
        var request = URLRequest(url: url)
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        return request
    }

    var body: some View {
        ZStack {
            Image(.background2Ic)
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()

            VStack(spacing: 0) {
                UexNavigationView(title: "Deposit") {
                    router.pop()
                }
                .padding(.top, 35)

                if let request = depositRequest {
                    DepositURLWebView(request: request)
                        .padding(.top, 8)
                } else {
                    ContentUnavailableView(
                        "Unable to load deposit",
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

private struct DepositURLWebView: UIViewRepresentable {
    let request: URLRequest

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        // Ізольоване сховище: не використовуємо cookies інших сесій (інший користувач після logout).
        config.websiteDataStore = .nonPersistent()
        let webView = WKWebView(frame: .zero, configuration: config)
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        webView.load(request)
        context.coordinator.lastLoadedURL = request.url
        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {
        // Якщо відкрили екран з іншим користувачем (інший token = інший URL) — перезавантажити.
        guard let currentURL = request.url, currentURL != context.coordinator.lastLoadedURL else { return }
        context.coordinator.lastLoadedURL = currentURL
        uiView.load(request)
    }

    final class Coordinator {
        var lastLoadedURL: URL?
    }
}

#Preview {
    DepositWebView()
        .environmentObject(Router())
}
