//
//  RemoteImageView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 08.01.2026.
//

import SwiftUI
import Combine

struct RemoteImageView: View {
    let imageUrl: URL?
    let placeholder: Image?
    let currencyCode: String?
    let useWebSVG: Bool
    @StateObject private var loader = ImageLoader()
    
    init(imageUrl: URL?, placeholder: Image? = nil, currencyCode: String? = nil, useWebSVG: Bool = false) {
        self.imageUrl = imageUrl
        self.placeholder = placeholder
        self.currencyCode = currencyCode
        self.useWebSVG = useWebSVG
    }
    
    var body: some View {
        Group {
            if let svgString = loader.svgString {
                if useWebSVG {
                    WebSVGView(svgString: svgString)
                        .aspectRatio(contentMode: .fit)
                } else {
                    SVGView(svgString: svgString)
                        .aspectRatio(contentMode: .fit)
                }
            } else if let image = loader.image {
                Image(uiImage: image)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
            } else if let placeholder = placeholder {
                placeholder
                    .resizable()
                    .aspectRatio(contentMode: .fit)
            } else if loader.isLoading {
                TwoCircleSpinner(
                    size: 18,
                    lineWidth: 3,
                    bgColor: Color.white.opacity(0.2),
                    highlightColor: Color.primaryBlue
                )
            } else {
                // Default placeholder - show a visible circle with border
                ZStack {
                    Circle()
                        .fill(Color.white.opacity(0.1))
                    Circle()
                        .stroke(Color.white.opacity(0.3), lineWidth: 1)
                }
            }
        }
        .task(id: imageUrl?.absoluteString) {
            if let url = imageUrl {
                print("RemoteImageView: Loading image from URL: \(url.absoluteString)")
                await loader.load(from: url)
            } else {
                print("RemoteImageView: No image URL provided. Currency code: \(currencyCode ?? "nil")")
            }
        }
    }
}

@MainActor
class ImageLoader: ObservableObject {
    @Published var image: UIImage?
    @Published var svgString: String?
    @Published var isLoading: Bool = false
    
    func load(from url: URL) async {
        isLoading = true
        svgString = nil
        do {
            if url.pathExtension.lowercased() == "svg" {
                svgString = try await ImageManager.shared.loadSVG(from: url)
                image = nil
                print("RemoteImageView: Successfully loaded SVG from \(url.absoluteString)")
            } else {
                image = try await ImageManager.shared.loadImage(from: url)
                print("RemoteImageView: Successfully loaded image from \(url.absoluteString)")
            }
        } catch {
            // Log error for debugging
            print("RemoteImageView: Failed to load image from \(url.absoluteString), error: \(error)")
            if url.pathExtension.lowercased() == "svg" {
                svgString = nil
            }
            image = nil
        }
        isLoading = false
    }
}
