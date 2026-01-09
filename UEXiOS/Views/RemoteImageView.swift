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
    @StateObject private var loader = ImageLoader()
    
    init(imageUrl: URL?, placeholder: Image? = nil, currencyCode: String? = nil) {
        self.imageUrl = imageUrl
        self.placeholder = placeholder
        self.currencyCode = currencyCode
    }
    
    var body: some View {
        Group {
            if let image = loader.image {
                Image(uiImage: image)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
            } else if let placeholder = placeholder {
                placeholder
                    .resizable()
                    .aspectRatio(contentMode: .fit)
            } else if loader.isLoading {
                // Show loader while loading
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    .scaleEffect(0.8)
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
        .task {
            if let url = imageUrl {
                await loader.load(from: url)
            }
        }
    }
}

@MainActor
class ImageLoader: ObservableObject {
    @Published var image: UIImage?
    @Published var isLoading: Bool = false
    
    func load(from url: URL) async {
        isLoading = true
        do {
            image = try await ImageManager.shared.loadImage(from: url)
        } catch {
            // Silently fail - placeholder will be shown
            image = nil
        }
        isLoading = false
    }
}
