//
//  DepositWebView.swift
//  UEXiOS
//

import SwiftUI
import WebKit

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

    @State private var loadError: String?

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

                if let errorMessage = loadError {
                    ContentUnavailableView(
                        "Something went wrong",
                        systemImage: "exclamationmark.triangle",
                        description: Text(errorMessage)
                    )
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if let request {
                    DepositConfirmWebViewContent(request: request, onLoadError: { message in
                        loadError = message
                    })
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

/// WebView that reports server errors (5xx) so we can show a friendly message instead of the error page.
private struct DepositConfirmWebViewContent: UIViewRepresentable {
    let request: URLRequest
    let onLoadError: (String) -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(onLoadError: onLoadError)
    }

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.websiteDataStore = .nonPersistent()
        let webView = WKWebView(frame: .zero, configuration: config)
        webView.navigationDelegate = context.coordinator
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        webView.load(request)
        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}

    final class Coordinator: NSObject, WKNavigationDelegate {
        let onLoadError: (String) -> Void

        init(onLoadError: @escaping (String) -> Void) {
            self.onLoadError = onLoadError
        }

        func webView(_ webView: WKWebView, decidePolicyFor navigationResponse: WKNavigationResponse, decisionHandler: @escaping (WKNavigationResponsePolicy) -> Void) {
            if let http = navigationResponse.response as? HTTPURLResponse, (500...599).contains(http.statusCode) {
                DispatchQueue.main.async { [onLoadError] in
                    onLoadError("Something went wrong on our end. We're working to fix the issue. Please try again later.")
                }
                decisionHandler(.cancel)
                return
            }
            decisionHandler(.allow)
        }

        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            DispatchQueue.main.async { [onLoadError] in
                onLoadError(error.localizedDescription)
            }
        }

        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
            DispatchQueue.main.async { [onLoadError] in
                onLoadError(error.localizedDescription)
            }
        }
    }
}

#Preview {
    DepositWebView()
        .environmentObject(Router())
}
