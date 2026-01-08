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
    
    private var fallbackImage: Image? {
        guard let code = currencyCode?.uppercased() else { return nil }
        
        // Map currency codes to asset images
        switch code {
        case "BTC":
            return Image(.btcIc)
        case "USD":
            return Image(.usdIc)
        case "USDT":
            return Image(.usdtIc)
        case "ETH":
            return Image(.ethIc)
        case "BNB":
            return Image(.bnbIc)
        case "ADA":
            return Image(.adaIc)
        case "DOGE":
            return Image(.dogeIc)
        default:
            return nil
        }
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
            } else if let fallback = fallbackImage {
                fallback
                    .resizable()
                    .aspectRatio(contentMode: .fit)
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
    
    func load(from url: URL) async {
        do {
            image = try await ImageManager.shared.loadImage(from: url)
        } catch {
            // Silently fail - placeholder will be shown
            image = nil
        }
    }
}
