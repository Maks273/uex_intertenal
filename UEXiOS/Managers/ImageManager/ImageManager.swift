//
//  ImageManager.swift
//  UEXiOS
//
//  Created by Maks Paidych on 08.01.2026.
//

import Foundation
import UIKit
import SwiftUI
import CryptoKit
import ImageIO

class ImageManager {
    static let shared = ImageManager()
    
    private let cache = NSCache<NSString, UIImage>()
    private let session: URLSession
    private let baseApiUrl: String
    private let diskCache = DiskImageCache()
    private var inFlightTasks: [String: Task<UIImage, Error>] = [:]
    private let inFlightLock = NSLock()
    
    private init() {
        let configuration = URLSessionConfiguration.default
        configuration.timeoutIntervalForRequest = 30.0
        configuration.timeoutIntervalForResource = 30.0
        session = URLSession(configuration: configuration)
        cache.countLimit = 200
        cache.totalCostLimit = 50 * 1024 * 1024
        
        // Base URL for API
        baseApiUrl = Constants.environment == .DEBUG 
            ? "https://api.stage-copr-qtech.site" 
            : "https://api.uex.us"
    }
    
    func imageUrl(for logoName: String?) -> URL? {
        guard let logoName = logoName, !logoName.isEmpty else {
            print("ImageManager: logoName is nil or empty")
            return nil
        }
        // Use the correct URL format for currency logos: /uploads/currency_logos/${logo}
        let urlString = baseApiUrl + "/uploads/currency_logos/" + logoName
        print("ImageManager: Constructed URL for currency logo: \(urlString)")
        return URL(string: urlString)
    }

    func paymentMethodImageUrl(for path: String?) -> URL? {
        guard let path = path, !path.isEmpty else {
            return nil
        }
        if path.hasPrefix("http://") || path.hasPrefix("https://") {
            return URL(string: path)
        }
        if path.hasPrefix("/") {
            return URL(string: baseApiUrl + path)
        }
        // Default to /assets/images/payment-method/ for simple filenames like "zelle.svg"
        return URL(string: baseApiUrl + "/assets/images/payment-method/" + path)
    }
    
    func transactionTypeImageUrl(for typeId: Int, svgData: String) -> URL? {
        // For SVG data, we'll handle it differently - return nil as we'll process SVG directly
        // But we can also check if it's a URL string
        if svgData.hasPrefix("http://") || svgData.hasPrefix("https://") {
            return URL(string: svgData)
        }
        // If it's a relative path, construct full URL
        if svgData.hasPrefix("/") {
            return URL(string: baseApiUrl + svgData)
        }
        // Otherwise, it's inline SVG data - return nil to indicate we need to process it directly
        return nil
    }
    
    func loadImage(from url: URL) async throws -> UIImage {
        // Check cache first
        // NSCache is thread-safe for basic operations
        let cacheKey = url.absoluteString as NSString
        if let cachedImage = cache.object(forKey: cacheKey) {
            return cachedImage
        }

        if let diskData = await diskCache.data(forKey: url.absoluteString) {
            if let diskImage = try? await decodeImage(from: diskData) {
                cache.setObject(diskImage, forKey: cacheKey, cost: diskData.count)
                return diskImage
            }
        }

        if let inFlightTask = getInFlightTask(forKey: url.absoluteString) {
            return try await inFlightTask.value
        }
        
        let task = Task<UIImage, Error> { [weak self] in
            guard let self else {
                throw ImageError.invalidData
            }
            defer {
                removeInFlightTask(forKey: url.absoluteString)
            }

            // Create request with authorization token
            var request = URLRequest(url: url)
            request.httpMethod = "GET"
            request.addValue("*/*", forHTTPHeaderField: "Accept")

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

            // Check if data is SVG
            if let dataString = String(data: data, encoding: .utf8), dataString.contains("<svg") {
                // Try to convert SVG to UIImage
                if let image = self.convertSVGToUIImage(svgString: dataString) {
                    cache.setObject(image, forKey: cacheKey, cost: data.count)
                    return image
                }
            }

            // Try to create UIImage from data (PNG, JPEG, etc.) off main thread
            let image = try await decodeImage(from: data)

            // Cache the image
            // NSCache is thread-safe for basic operations
            cache.setObject(image, forKey: cacheKey, cost: data.count)
            await diskCache.store(data: data, forKey: url.absoluteString)

            return image
        }

        setInFlightTask(task, forKey: url.absoluteString)
        return try await task.value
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
        Task {
            await diskCache.clear()
        }
    }

    func prefetchImages(urls: [URL], maxConcurrent: Int = 4) {
        let uniqueUrls = Array(
            Set(urls.map { $0.absoluteString })
        ).compactMap { URL(string: $0) }
        guard !uniqueUrls.isEmpty else { return }

        let concurrency = max(1, maxConcurrent)
        Task.detached(priority: .utility) { [weak self] in
            guard let self else { return }
            var index = 0
            while index < uniqueUrls.count {
                let end = min(index + concurrency, uniqueUrls.count)
                let slice = uniqueUrls[index..<end]
                await withTaskGroup(of: Void.self) { group in
                    for url in slice {
                        group.addTask { [weak self] in
                            guard let self else { return }
                            _ = try? await self.loadImage(from: url)
                        }
                    }
                }
                index = end
            }
        }
    }
    
    // Convert SVG string to UIImage
    private func convertSVGToUIImage(svgString: String) -> UIImage? {
        // For SVG support, we'll use a simple approach:
        // Try to render SVG using WebKit (requires WebKit import)
        // For now, return nil - we'll handle SVG rendering in the view layer
        // This method can be enhanced later with proper SVG rendering library
        return nil
    }

    private func decodeImage(from data: Data) async throws -> UIImage {
        try await Task.detached(priority: .utility) {
            if let image = UIImage(data: data) {
                return image
            }

            // Fallback for formats that `UIImage(data:)` may not decode (e.g. WebP on some iOS versions).
            if let image = await Self.decodeWithImageIO(data: data) {
                return image
            }

            throw ImageError.invalidData
        }.value
    }

    private static func decodeWithImageIO(data: Data) -> UIImage? {
        let cfData = data as CFData
        guard let source = CGImageSourceCreateWithData(cfData, nil) else {
            return nil
        }
        guard let cgImage = CGImageSourceCreateImageAtIndex(source, 0, nil) else {
            return nil
        }
        return UIImage(cgImage: cgImage)
    }

    private func getInFlightTask(forKey key: String) -> Task<UIImage, Error>? {
        inFlightLock.lock()
        defer { inFlightLock.unlock() }
        return inFlightTasks[key]
    }

    private func setInFlightTask(_ task: Task<UIImage, Error>, forKey key: String) {
        inFlightLock.lock()
        inFlightTasks[key] = task
        inFlightLock.unlock()
    }

    private func removeInFlightTask(forKey key: String) {
        inFlightLock.lock()
        inFlightTasks[key] = nil
        inFlightLock.unlock()
    }
    
    // Load SVG from URL or inline data
    func loadSVG(from url: URL) async throws -> String {
        // Check cache for SVG string
        let cacheKey = url.absoluteString + "_svg" as NSString
        if let cachedSVG = UserDefaults.standard.string(forKey: cacheKey as String) {
            return cachedSVG
        }
        
        // Create request with authorization token
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.addValue("image/svg+xml,*/*", forHTTPHeaderField: "Accept")
        
        // Add authorization token if available
        if let token = KeychainManager.shared.getAccessToken() {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        
        // Download SVG (off main thread)
        let (data, response) = try await session.data(for: request)
        
        // Check HTTP status code
        if let httpResponse = response as? HTTPURLResponse {
            guard (200...299).contains(httpResponse.statusCode) else {
                throw ImageError.httpError(statusCode: httpResponse.statusCode)
            }
        }
        
        // Convert data to string
        let svgString = String(decoding: data, as: UTF8.self)
        guard svgString.contains("<svg") else {
            throw ImageError.invalidData
        }
        
        // Cache the SVG string
        UserDefaults.standard.set(svgString, forKey: cacheKey as String)
        
        return svgString
    }
}

private actor DiskImageCache {
    private let directory: URL

    init(folderName: String = "UEXImageCache") {
        let cachesDirectory = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first!
        directory = cachesDirectory.appendingPathComponent(folderName, isDirectory: true)
        if !FileManager.default.fileExists(atPath: directory.path) {
            try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        }
    }

    func data(forKey key: String) -> Data? {
        let fileURL = cacheFileURL(forKey: key)
        return try? Data(contentsOf: fileURL)
    }

    func store(data: Data, forKey key: String) {
        let fileURL = cacheFileURL(forKey: key)
        try? data.write(to: fileURL, options: [.atomic])
    }

    func clear() {
        let fileManager = FileManager.default
        guard let contents = try? fileManager.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil) else {
            return
        }
        for url in contents {
            try? fileManager.removeItem(at: url)
        }
    }

    private func cacheFileURL(forKey key: String) -> URL {
        let hashedKey = sha256Hex(key)
        return directory.appendingPathComponent(hashedKey).appendingPathExtension("img")
    }

    private func sha256Hex(_ input: String) -> String {
        let data = Data(input.utf8)
        let hash = SHA256.hash(data: data)
        return hash.map { String(format: "%02x", $0) }.joined()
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

