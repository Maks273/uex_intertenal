//
//  AuthWebView.swift
//  UEXiOS
//
//

import SwiftUI
import WebKit

enum AuthWebConstants {
    static var webBaseUrl: String {
        Constants.environment == .DEBUG
            ? "https://stage-copr-qtech.site"
            : "https://uex.us"
    }
}

struct AuthWebView: View {
    let title: String
    let path: String
    let additionalQueryItems: [URLQueryItem]

    @EnvironmentObject var router: Router

    init(
        title: String,
        path: String,
        additionalQueryItems: [URLQueryItem] = []
    ) {
        self.title = title
        self.path = path
        self.additionalQueryItems = additionalQueryItems
    }

    private var request: URLRequest? {
        guard let token = KeychainManager.shared.getAccessToken(), !token.isEmpty else {
            return nil
        }
        var components = URLComponents(string: "\(AuthWebConstants.webBaseUrl)/\(path)")
        var items: [URLQueryItem] = [
            URLQueryItem(name: "auth", value: "jwt"),
            URLQueryItem(name: "token", value: token)
        ]
        items.append(contentsOf: additionalQueryItems)
        components?.queryItems = items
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
                UexNavigationView(title: title) {
                    router.pop()
                }
                .padding(.top, 35)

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
