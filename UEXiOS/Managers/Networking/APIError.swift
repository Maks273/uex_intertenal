//
//  APIError.swift
//  UEXiOS
//
//  Created by Maks Paidych on 06.08.2025.
//

import Foundation

enum APIError: Error {
    case invalidURL, badResponse(statusCode: Int, data: Data? = nil), cannotDecode, cannotEncode, maxRetriesExceeded
    
    var errorResponse: (title: String?, messages: [String])? {
        switch self {
        case .badResponse(_, let data):
            if let data {
                let jsonDecoder = JSONDecoder()
                jsonDecoder.keyDecodingStrategy = .convertFromSnakeCase
//                let response = try? jsonDecoder.decode(DataContainer<ErrorResponse>.self, from: data)
                return nil
            }
            return nil
        default:
            return nil
        }
    }
    
    var displayError: String {
        return (errorResponse?.title ?? "") + "\n" + (errorResponse?.messages.joined(separator: "\n") ?? "")
    }
}
