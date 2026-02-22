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

/// Full-screen WebView for deposit confirmation (loads confirm_url from API).
/// - onBack: user tapped back (dismiss only).
/// - onPaymentSuccess: we detected successful payment from the page (dismiss and navigate to Complete).
struct DepositConfirmWebView: View {
    let url: URL
    let onBack: () -> Void
    let onPaymentSuccess: () -> Void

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
                UexNavigationView(title: "Deposit", onAction: onBack, showBackButton: false)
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
                    DepositConfirmWebViewContent(
                        request: request,
                        onLoadError: { loadError = $0 },
                        onPaymentSuccess: onPaymentSuccess
                    )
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

/// Returns true if the URL indicates a successful deposit (e.g. redirect from payment provider or backend success page).
private func isDepositSuccessURL(_ url: URL?) -> Bool {
    guard let url else { return false }
    let path = url.path.lowercased()
    let query = url.query?.lowercased() ?? ""
    if path.contains("success") || path.contains("complete") { return true }
    if query.contains("status=success") || query.contains("result=success") { return true }
    return false
}

/// WebView that reports server errors (5xx) and detects payment success via URL (e.g. redirect to .../success).
private struct DepositConfirmWebViewContent: UIViewRepresentable {
    let request: URLRequest
    let onLoadError: (String) -> Void
    let onPaymentSuccess: () -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(onLoadError: onLoadError, onPaymentSuccess: onPaymentSuccess)
    }

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.websiteDataStore = .nonPersistent()
        let coordinator = context.coordinator
        config.userContentController.add(coordinator, name: "depositSuccess")
        let webView = WKWebView(frame: .zero, configuration: config)
        webView.navigationDelegate = coordinator
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        webView.load(request)
        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}

    final class Coordinator: NSObject, WKNavigationDelegate, WKScriptMessageHandler {
        let onLoadError: (String) -> Void
        let onPaymentSuccess: () -> Void
        private var didReportSuccess = false

        init(onLoadError: @escaping (String) -> Void, onPaymentSuccess: @escaping () -> Void) {
            self.onLoadError = onLoadError
            self.onPaymentSuccess = onPaymentSuccess
        }

        func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
            guard message.name == "depositSuccess" else { return }
            reportSuccessOnce()
        }

        private func reportSuccessOnce() {
            guard !didReportSuccess else { return }
            didReportSuccess = true
            DispatchQueue.main.async { [onPaymentSuccess] in
                onPaymentSuccess()
            }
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

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            guard !didReportSuccess, isDepositSuccessURL(webView.url) else { return }
            reportSuccessOnce()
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
