//
//  APIError.swift
//  NeuroBrave HIA
//
//  Created by Borys Sanin (SousAsoft) on 10.06.2024.
//

import Foundation

enum APIError: Error {
    case invalidURL, badResponse(statusCode: Int, data: Data? = nil), cannotDecode, cannotEncode, maxRetriesExceeded
    
//    var errorResponse: ErrorResponse? {
//        switch self {
//        case .badResponse(_, let data):
//            if let data {
//                let jsonDecoder = JSONDecoder()
//                jsonDecoder.keyDecodingStrategy = .convertFromSnakeCase
//                return try? jsonDecoder.decode(ErrorResponse.self, from: data)
//            }
//            return nil
//        default:
//            return nil
//        }
//    }
}
