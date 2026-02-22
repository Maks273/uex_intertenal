//
//  AuthWebView.swift
//  UEXiOS
//
//

import SwiftUI
import WebKit

enum AuthWebConstants {
    static var webBaseUrl: String { EnvironmentConfig.webBaseURL }
}

struct AuthWebView: View {
    let title: String
    let path: String?
    let fullURL: URL?
    let additionalQueryItems: [URLQueryItem]

    @EnvironmentObject var router: Router

    /// Use path (relative to web base) to build URL with auth query params.
    init(
        title: String,
        path: String,
        additionalQueryItems: [URLQueryItem] = []
    ) {
        self.title = title
        self.path = path
        self.fullURL = nil
        self.additionalQueryItems = additionalQueryItems
    }

    /// Use full URL (e.g. from deposit confirm-url API); Bearer token is still added to the request.
    init(title: String, url: URL) {
        self.title = title
        self.path = nil
        self.fullURL = url
        self.additionalQueryItems = []
    }

    private var request: URLRequest? {
        guard let token = KeychainManager.shared.getAccessToken(), !token.isEmpty else {
            return nil
        }
        let url: URL?
        if let fullURL {
            url = fullURL
        } else if let path, let components = URLComponents(string: "\(AuthWebConstants.webBaseUrl)/\(path)") {
            var items: [URLQueryItem] = [
                URLQueryItem(name: "auth", value: "jwt"),
                URLQueryItem(name: "token", value: token)
            ]
            items.append(contentsOf: additionalQueryItems)
            var c = components
            c.queryItems = (c.queryItems ?? []) + items
            url = c.url
        } else {
            url = nil
        }
        guard let url else { return nil }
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
                UexNavigationView(title: title) {
                    router.pop()
                }
                .padding(.top, 35)
                .padding(.horizontal, 23)

                if let request = request {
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

struct AuthWebViewContent: UIViewRepresentable {
    let request: URLRequest

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.websiteDataStore = .nonPersistent()
        let webView = WKWebView(frame: .zero, configuration: config)
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        webView.load(request)
        context.coordinator.lastLoadedURL = request.url
        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {
        guard let currentURL = request.url, currentURL != context.coordinator.lastLoadedURL else { return }
        context.coordinator.lastLoadedURL = currentURL
        uiView.load(request)
    }

    final class Coordinator {
        var lastLoadedURL: URL?
    }
}
