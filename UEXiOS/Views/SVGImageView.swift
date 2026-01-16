//
//  SVGImageView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 09.01.2026.
//

import SwiftUI
import WebKit

struct SVGImageView: View {
    let svgString: String?
    let url: URL?
    let size: CGSize
    
    @State private var image: UIImage?
    @State private var isLoading = true
    
    init(svgString: String? = nil, url: URL? = nil, size: CGSize = CGSize(width: 28, height: 28)) {
        self.svgString = svgString
        self.url = url
        self.size = size
    }
    
    var body: some View {
        Group {
            if let image = image {
                Image(uiImage: image)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: size.width, height: size.height)
            } else if isLoading {
                // Placeholder while loading
                ZStack {
                    Circle()
                        .fill(Color.white.opacity(0.1))
                    Circle()
                        .stroke(Color.white.opacity(0.3), lineWidth: 1)
                }
                .frame(width: size.width, height: size.height)
            } else {
                // Placeholder if failed to load
                ZStack {
                    Circle()
                        .fill(Color.white.opacity(0.1))
                    Circle()
                        .stroke(Color.white.opacity(0.3), lineWidth: 1)
                }
                .frame(width: size.width, height: size.height)
            }
        }
        .task(id: cacheKey) {
            await loadSVG()
        }
    }
    
    private func loadSVG() async {
        // If we have inline SVG string, use it directly
        if let svgString = svgString, !svgString.isEmpty {
            if svgString.contains("<svg") {
                // Inline SVG
                await render(svgString: svgString)
            } else if svgString.hasPrefix("http://") || svgString.hasPrefix("https://") {
                // URL string - try to load it
                if let url = URL(string: svgString) {
                    await loadFromURL(url)
                } else {
                    await MainActor.run {
                        isLoading = false
                    }
                }
            } else {
                await MainActor.run {
                    isLoading = false
                }
            }
        } else if let url = url {
            // Load from URL
            await loadFromURL(url)
        } else {
            await MainActor.run {
                isLoading = false
            }
        }
    }
    
    private func loadFromURL(_ url: URL) async {
        do {
            let svgString = try await ImageManager.shared.loadSVG(from: url)
            await render(svgString: svgString)
        } catch {
            print("SVGImageView: Failed to load SVG from URL: \(url.absoluteString), error: \(error)")
            await MainActor.run {
                isLoading = false
            }
        }
    }
    
    private func render(svgString: String) async {
        do {
            let rendered = try await SVGRenderer.shared.render(svgString: svgString, size: size)
            await MainActor.run {
                image = rendered
                isLoading = false
            }
        } catch {
            print("SVGImageView: Failed to render SVG, error: \(error)")
            await MainActor.run {
                isLoading = false
            }
        }
    }

    private var cacheKey: String {
        let sourceKey = svgString ?? url?.absoluteString ?? "empty"
        return "\(sourceKey.hashValue)-\(Int(size.width))x\(Int(size.height))"
    }
}

// Shared process pool to reduce WebContent processes
private let sharedProcessPool = WKProcessPool()

// Shared configuration to reuse across all WebViews
private let sharedConfiguration: WKWebViewConfiguration = {
    let config = WKWebViewConfiguration()
    config.processPool = sharedProcessPool
    config.allowsInlineMediaPlayback = true
    config.mediaTypesRequiringUserActionForPlayback = []
    config.preferences.javaScriptEnabled = false
    config.preferences.minimumFontSize = 0
    return config
}()

@MainActor
final class SVGRenderer: NSObject, WKNavigationDelegate {
    static let shared = SVGRenderer()
    
    private let cache = NSCache<NSString, UIImage>()
    private let webView: WKWebView
    private var continuation: CheckedContinuation<UIImage, Error>?
    private var pendingSize: CGSize = .zero
    private var isRendering = false
    private var renderWaiters: [CheckedContinuation<Void, Never>] = []
    private var inFlightTasks: [String: Task<UIImage, Error>] = [:]
    
    private override init() {
        let webView = WKWebView(frame: .zero, configuration: sharedConfiguration)
        webView.backgroundColor = .clear
        webView.isOpaque = false
        webView.scrollView.isScrollEnabled = false
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        webView.isUserInteractionEnabled = false
        webView.allowsLinkPreview = false
        self.webView = webView
        super.init()
        self.webView.navigationDelegate = self
    }
    
    func render(svgString: String, size: CGSize) async throws -> UIImage {
        let cacheKey = "\(svgString.hashValue)-\(Int(size.width))x\(Int(size.height))" as NSString
        if let cached = cache.object(forKey: cacheKey) {
            return cached
        }
        if let inFlight = inFlightTasks[cacheKey as String] {
            return try await inFlight.value
        }
        
        let task = Task<UIImage, Error> { [weak self] in
            guard let self else {
                throw SVGRenderError.rendererDeallocated
            }
            let image = try await self.renderInternal(svgString: svgString, size: size)
            self.cache.setObject(image, forKey: cacheKey)
            return image
        }
        
        inFlightTasks[cacheKey as String] = task
        defer { inFlightTasks[cacheKey as String] = nil }
        return try await task.value
    }
    
    private func renderInternal(svgString: String, size: CGSize) async throws -> UIImage {
        await acquireRenderSlot()
        defer { releaseRenderSlot() }
        
        let html = createHTMLWrapper(svgString: svgString, size: size)
        webView.frame = CGRect(origin: .zero, size: size)
        pendingSize = size
        return try await loadAndSnapshot(html: html)
    }
    
    private func loadAndSnapshot(html: String) async throws -> UIImage {
        try await withCheckedThrowingContinuation { continuation in
            self.continuation = continuation
            webView.loadHTMLString(html, baseURL: nil)
        }
    }
    
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        let config = WKSnapshotConfiguration()
        config.rect = CGRect(origin: .zero, size: pendingSize)
        webView.takeSnapshot(with: config) { [weak self] image, error in
            guard let self else { return }
            if let image {
                self.continuation?.resume(returning: image)
            } else {
                self.continuation?.resume(throwing: error ?? SVGRenderError.snapshotFailed)
            }
            self.continuation = nil
        }
    }
    
    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        continuation?.resume(throwing: error)
        continuation = nil
    }
    
    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        continuation?.resume(throwing: error)
        continuation = nil
    }
    
    private func createHTMLWrapper(svgString: String, size: CGSize) -> String {
        let width = Int(size.width)
        let height = Int(size.height)
        
        var processedSVG = svgString
        if !processedSVG.contains("class=") {
            processedSVG = processedSVG.replacingOccurrences(of: "<svg", with: "<svg class=\"transaction-icon\"")
        }
        
        return """
        <!DOCTYPE html>
        <html>
        <head>
            <meta name="viewport" content="width=device-width, initial-scale=1.0">
            <style>
                * {
                    margin: 0;
                    padding: 0;
                    box-sizing: border-box;
                }
                body {
                    margin: 0;
                    padding: 0;
                    display: flex;
                    justify-content: center;
                    align-items: center;
                    background: transparent;
                    width: 100%;
                    height: 100%;
                    overflow: hidden;
                }
                svg.transaction-icon,
                svg {
                    width: \(width)px;
                    height: \(height)px;
                    display: block;
                    margin: auto;
                    fill: #FFFFFF;
                    color: #FFFFFF;
                }
                svg * {
                    fill: #FFFFFF !important;
                    stroke: #FFFFFF !important;
                    color: #FFFFFF !important;
                }
            </style>
        </head>
        <body>
            \(processedSVG)
        </body>
        </html>
        """
    }
    
    private func acquireRenderSlot() async {
        if !isRendering {
            isRendering = true
            return
        }
        await withCheckedContinuation { continuation in
            renderWaiters.append(continuation)
        }
    }
    
    private func releaseRenderSlot() {
        if renderWaiters.isEmpty {
            isRendering = false
            return
        }
        let continuation = renderWaiters.removeFirst()
        continuation.resume()
    }
}

enum SVGRenderError: Error {
    case snapshotFailed
    case rendererDeallocated
}

