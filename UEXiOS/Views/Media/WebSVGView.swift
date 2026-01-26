//
//  WebSVGView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 26.01.2026.
//

import SwiftUI
import WebKit

struct WebSVGView: UIViewRepresentable {
    let svgString: String

    func makeUIView(context: Context) -> WKWebView {
        let view = WKWebView()
        view.isOpaque = false
        view.backgroundColor = .clear
        view.scrollView.backgroundColor = .clear
        view.scrollView.isScrollEnabled = false
        return view
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {
        let html = """
        <html>
        <head>
        <meta name="viewport" content="width=device-width, height=device-height, initial-scale=1.0, maximum-scale=1.0"/>
        <style>
        html, body { margin:0; padding:0; background:transparent; overflow:hidden; }
        svg { width:100%; height:100%; display:block; }
        </style>
        </head>
        <body>
        \(svgString)
        </body>
        </html>
        """
        uiView.loadHTMLString(html, baseURL: nil)
    }
}

