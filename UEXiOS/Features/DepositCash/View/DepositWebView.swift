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
/// - onPaymentSuccess: we detected successful payment (dismiss and navigate to Complete).
/// - onPaymentError: we detected error from page/URL (dismiss and show toast with message).
struct DepositConfirmWebView: View {
    let url: URL
    let onBack: () -> Void
    let onPaymentSuccess: () -> Void
    let onPaymentError: (String) -> Void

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
                UexNavigationView(title: "Deposit", onAction: onBack)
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
                        onPaymentSuccess: onPaymentSuccess,
                        onPaymentError: onPaymentError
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

/// If the URL indicates a failed deposit (e.g. redirect to error page), returns (true, message). Message from query param `error`, `message`, or nil for default.
private func depositErrorFromURL(_ url: URL?) -> (isError: Bool, message: String?) {
    guard let url else { return (false, nil) }
    let path = url.path.lowercased()
    let query = url.query ?? ""
    if path.contains("error") || path.contains("fail") { return (true, nil) }
    guard let components = URLComponents(url: url, resolvingAgainstBaseURL: false), let items = components.queryItems else { return (false, nil) }
    let lowerQuery = query.lowercased()
    if lowerQuery.contains("status=error") || lowerQuery.contains("result=error") || lowerQuery.contains("status=fail") {
        let msg = items.first(where: { $0.name.lowercased() == "message" })?.value
            ?? items.first(where: { $0.name.lowercased() == "error" })?.value
        return (true, msg)
    }
    return (false, nil)
}

/// WebView that reports server errors (5xx), detects payment success or error via URL / JS.
private struct DepositConfirmWebViewContent: UIViewRepresentable {
    let request: URLRequest
    let onLoadError: (String) -> Void
    let onPaymentSuccess: () -> Void
    let onPaymentError: (String) -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(onLoadError: onLoadError, onPaymentSuccess: onPaymentSuccess, onPaymentError: onPaymentError)
    }

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.websiteDataStore = .nonPersistent()
        let coordinator = context.coordinator
        config.userContentController.add(coordinator, name: "depositSuccess")
        config.userContentController.add(coordinator, name: "depositError")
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
        let onPaymentError: (String) -> Void
        private var didReportSuccess = false
        private var didReportError = false

        init(onLoadError: @escaping (String) -> Void, onPaymentSuccess: @escaping () -> Void, onPaymentError: @escaping (String) -> Void) {
            self.onLoadError = onLoadError
            self.onPaymentSuccess = onPaymentSuccess
            self.onPaymentError = onPaymentError
        }

        func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
            switch message.name {
            case "depositSuccess":
                reportSuccessOnce()
            case "depositError":
                let msg: String
                if let s = message.body as? String, !s.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    msg = s
                } else {
                    msg = "Something went wrong"
                }
                reportErrorOnce(msg)
            default:
                break
            }
        }

        private func reportSuccessOnce() {
            guard !didReportSuccess, !didReportError else { return }
            didReportSuccess = true
            DispatchQueue.main.async { [onPaymentSuccess] in
                onPaymentSuccess()
            }
        }

        private func reportErrorOnce(_ message: String) {
            guard !didReportSuccess, !didReportError else { return }
            didReportError = true
            DispatchQueue.main.async { [onPaymentError] in
                onPaymentError(message)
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
            let url = webView.url
            if !didReportSuccess, !didReportError, isDepositSuccessURL(url) {
                reportSuccessOnce()
                return
            }
            if !didReportSuccess, !didReportError {
                let (isError, message) = depositErrorFromURL(url)
                if isError {
                    reportErrorOnce(message ?? "Something went wrong")
                }
            }
        }

        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            DispatchQueue.main.async { [weak self, onLoadError] in
                onLoadError(error.localizedDescription)
                let msg = self?.userFacingMessage(for: error) ?? "Something went wrong"
                self?.reportErrorOnce(msg)
            }
        }

        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
            DispatchQueue.main.async { [weak self, onLoadError] in
                onLoadError(error.localizedDescription)
                let msg = self?.userFacingMessage(for: error) ?? "Something went wrong"
                self?.reportErrorOnce(msg)
            }
        }

        private func userFacingMessage(for error: Error) -> String {
            let nsError = error as NSError
            if nsError.code == NSURLErrorCancelled { return "Request was cancelled. Please try again." }
            let msg = error.localizedDescription
            return msg.isEmpty ? "Something went wrong" : msg
        }
    }
}

#Preview {
    DepositWebView()
        .environmentObject(Router())
}
