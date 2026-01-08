//
//  LaravelPaginationContainer.swift
//  UEXiOS
//
//  Created by Maks Paidych on 08.01.2026.
//

import Foundation

struct LaravelPaginationContainer<T: Decodable>: Decodable {
    let data: [T]
    let currentPage: Int
    let perPage: Int
    let total: Int
    let from: Int?
    let to: Int?
    let lastPage: Int
    let firstPageUrl: String?
    let lastPageUrl: String?
    let nextPageUrl: String?
    let prevPageUrl: String?
    let path: String?
    let links: [PaginationLink]?
    
    // Using automatic key decoding from APIManager's keyDecodingStrategy = .convertFromSnakeCase
    // No custom CodingKeys needed - Swift will automatically convert snake_case to camelCase
    
    var hasNextPage: Bool {
        return nextPageUrl != nil
    }
    
    var hasPreviousPage: Bool {
        return prevPageUrl != nil
    }
}

struct PaginationLink: Codable {
    let url: String?
    let label: String
    let active: Bool
}

