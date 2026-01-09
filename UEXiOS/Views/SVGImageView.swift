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
    
    @State private var svgContent: String?
    @State private var isLoading = true
    
    init(svgString: String? = nil, url: URL? = nil, size: CGSize = CGSize(width: 28, height: 28)) {
        self.svgString = svgString
        self.url = url
        self.size = size
    }
    
    var body: some View {
        Group {
            if let svgContent = svgContent {
                WebView(htmlString: svgContent, size: size)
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
        .task {
            await loadSVG()
        }
    }
    
    private func loadSVG() async {
        // If we have inline SVG string, use it directly
        if let svgString = svgString, !svgString.isEmpty {
            if svgString.contains("<svg") {
                // Inline SVG
                await MainActor.run {
                    svgContent = createHTMLWrapper(svgString: svgString)
                    isLoading = false
                }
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
            await MainActor.run {
                svgContent = createHTMLWrapper(svgString: svgString)
                isLoading = false
            }
        } catch {
            print("SVGImageView: Failed to load SVG from URL: \(url.absoluteString), error: \(error)")
            await MainActor.run {
                isLoading = false
            }
        }
    }
    
    private func createHTMLWrapper(svgString: String) -> String {
        // Wrap SVG in HTML for proper rendering in WebView
        // Scale SVG to fit the desired size and set color to white
        let width = Int(size.width)
        let height = Int(size.height)
        
        // Process SVG to ensure white/light color for dark theme
        var processedSVG = svgString
        // Use CSS filter or replace fill colors - CSS is more reliable
        // Add class to SVG for styling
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

struct WebView: UIViewRepresentable {
    let htmlString: String
    let size: CGSize
    
    func makeUIView(context: Context) -> WKWebView {
        // Use shared configuration to reduce WebContent processes
        let webView = WKWebView(frame: .zero, configuration: sharedConfiguration)
        webView.backgroundColor = .clear
        webView.isOpaque = false
        webView.scrollView.isScrollEnabled = false
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        // Disable user interaction to improve performance
        webView.isUserInteractionEnabled = false
        // Disable link preview
        webView.allowsLinkPreview = false
        return webView
    }
    
    func updateUIView(_ webView: WKWebView, context: Context) {
        // Only reload if content changed
        if webView.url == nil || context.coordinator.lastHTML != htmlString {
            webView.loadHTMLString(htmlString, baseURL: nil)
            context.coordinator.lastHTML = htmlString
        }
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator()
    }
    
    class Coordinator {
        var lastHTML: String?
    }
}

