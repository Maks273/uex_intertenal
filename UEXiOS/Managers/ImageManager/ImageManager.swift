//
//  ImageManager.swift
//  UEXiOS
//
//  Created by Maks Paidych on 08.01.2026.
//

import Foundation
import UIKit
import SwiftUI

class ImageManager {
    static let shared = ImageManager()
    
    private let cache = NSCache<NSString, UIImage>()
    private let session: URLSession
    private let baseImageUrl: String
    
    private init() {
        let configuration = URLSessionConfiguration.default
        configuration.timeoutIntervalForRequest = 30.0
        configuration.timeoutIntervalForResource = 30.0
        session = URLSession(configuration: configuration)
        
        // Base URL for images - try different paths
        let baseApiUrl = Constants.environment == .DEBUG 
            ? "https://api.stage-copr-qtech.site" 
            : "https://api.uex.us"
        // Try /api/storage/currencies/ first (with API prefix)
        // If that doesn't work, fallback to /storage/currencies/
        baseImageUrl = baseApiUrl + "/api/storage/currencies/"
    }
    
    func imageUrl(for logoName: String?) -> URL? {
        guard let logoName = logoName, !logoName.isEmpty else {
            return nil
        }
        return URL(string: baseImageUrl + logoName)
    }
    
    func loadImage(from url: URL) async throws -> UIImage {
        // Check cache first
        // NSCache is thread-safe for basic operations
        let cacheKey = url.absoluteString as NSString
        if let cachedImage = cache.object(forKey: cacheKey) {
            return cachedImage
        }
        
        // Create request with authorization token
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.addValue("application/json", forHTTPHeaderField: "Accept")
        
        // Add authorization token if available
        if let token = KeychainManager.shared.getAccessToken() {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
            print("ImageManager: Loading image with auth token from \(url.absoluteString)")
        } else {
            print("ImageManager: Loading image without auth token from \(url.absoluteString)")
        }
        
        // Download image (off main thread)
        let (data, response) = try await session.data(for: request)
        
        // Check HTTP status code
        if let httpResponse = response as? HTTPURLResponse {
            guard (200...299).contains(httpResponse.statusCode) else {
                // Log all errors for debugging
                let errorMessage = String(data: data, encoding: .utf8) ?? "Unknown error"
                print("ImageManager: HTTP \(httpResponse.statusCode) for \(url.absoluteString)")
                print("ImageManager: Response: \(errorMessage.prefix(500))")
                
                // Try one alternative URL if 404 (without /api/ prefix)
                if httpResponse.statusCode == 404 && url.absoluteString.contains("/api/storage/") {
                    let alternativeUrlString = url.absoluteString.replacingOccurrences(of: "/api/storage/", with: "/storage/")
                    if let alternativeUrl = URL(string: alternativeUrlString) {
                        print("ImageManager: Trying alternative URL: \(alternativeUrlString)")
                        do {
                            return try await loadImage(from: alternativeUrl)
                        } catch {
                            // If alternative also fails, throw error
                            print("ImageManager: Alternative URL also failed for \(url.absoluteString)")
                            throw ImageError.httpError(statusCode: httpResponse.statusCode)
                        }
                    }
                }
                throw ImageError.httpError(statusCode: httpResponse.statusCode)
            }
        }
        
        // Validate data is not empty
        guard !data.isEmpty else {
            print("ImageManager: Empty data received from \(url.absoluteString)")
            throw ImageError.invalidData
        }
        
        // Try to create UIImage from data
        guard let image = UIImage(data: data) else {
            print("ImageManager: Cannot create UIImage from data. Data size: \(data.count) bytes")
            // Log first few bytes to help diagnose
            if data.count > 0 {
                let preview = data.prefix(100).map { String(format: "%02x", $0) }.joined(separator: " ")
                print("ImageManager: First 100 bytes (hex): \(preview)")
                if let stringPreview = String(data: data.prefix(200), encoding: .utf8) {
                    print("ImageManager: First 200 bytes (as string): \(stringPreview)")
                }
            }
            throw ImageError.invalidData
        }
        
        // Cache the image
        // NSCache is thread-safe for basic operations
        cache.setObject(image, forKey: cacheKey)
        
        return image
    }
    
    func loadImage(from urlString: String?) async throws -> UIImage? {
        guard let urlString = urlString, !urlString.isEmpty,
              let url = URL(string: urlString) else {
            return nil
        }
        return try await loadImage(from: url)
    }
    
    func clearCache() {
        cache.removeAllObjects()
    }
}

enum ImageError: Error {
    case invalidData
    case invalidURL
    case httpError(statusCode: Int)
    
    var localizedDescription: String {
        switch self {
        case .invalidData:
            return "Invalid image data"
        case .invalidURL:
            return "Invalid URL"
        case .httpError(let statusCode):
            return "HTTP error: \(statusCode)"
        }
    }
}

