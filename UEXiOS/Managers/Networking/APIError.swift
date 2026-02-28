//
//  APIError.swift
//  UEXiOS
//
//  Created by Maks Paidych on 06.08.2025.
//

import Foundation

enum APIError: Error {
    case invalidURL, badResponse(statusCode: Int, data: Data? = nil), cannotDecode, cannotEncode, maxRetriesExceeded
    
    var statusCode: Int? {
        switch self {
        case .badResponse(let statusCode, _):
            return statusCode
        default:
            return nil
        }
    }
    
    var errorMessage: String {
        switch self {
        case .badResponse(let statusCode, let data):
            if let data = data {
                // Parse error message from JSON using JSONSerialization (no MainActor isolation issues)
                guard let json = try? JSONSerialization.jsonObject(with: data) else {
                    return "Server error (Code: \(statusCode))"
                }
                
                // For 4xx, prefer root "message" so backend messages (e.g. "UEXC is being upgraded - please try again later") are always shown
                if statusCode >= 400, statusCode < 500,
                   let dict = json as? [String: Any] {
                    if let errors = dict["errors"] as? [String: String], !errors.isEmpty {
                        return errors.values.joined(separator: "\n")
                    } else if let message = dict["message"] as? String, !message.isEmpty {
                        return message
                    }
                }
                
                // Try DataContainer format: { "data": { "errors": [...] }, "status": false }
                if let dict = json as? [String: Any],
                   let dataDict = dict["data"] as? [String: Any],
                   let errors = dataDict["errors"] as? [String] {
                    return errors.joined(separator: "\n")
                }

                // Prefer detailed validation errors over generic "message".
                // Backend often returns: { "message": "Validation error", "errors": { ... } }
                if let dict = json as? [String: Any] {
                    // Try "errors" key at root level (could be array or dictionary)
                    if let errors = dict["errors"] as? [String] {
                        return errors.joined(separator: "\n")
                    }
                    // Try errors as dictionary of arrays: { "errors": { "email": ["Invalid email"] } }
                    if let errorsDict = dict["errors"] as? [String: [String]] {
                        let allErrors = errorsDict.values.flatMap { $0 }
                        if !allErrors.isEmpty {
                            return allErrors.joined(separator: "\n")
                        }
                    }
                    // Try errors as dictionary of strings: { "errors": { "metadata": "..." } }
                    if let errorsDict = dict["errors"] as? [String: String] {
                        let allErrors = Array(errorsDict.values).filter { !$0.isEmpty }
                        if !allErrors.isEmpty {
                            return allErrors.joined(separator: "\n")
                        }
                    }
                    // Try mixed errors dictionary: { "errors": { "phone": "...", "email": ["..."] } }
                    if let errorsAny = dict["errors"] as? [String: Any] {
                        var messages: [String] = []
                        for value in errorsAny.values {
                            if let str = value as? String, !str.isEmpty {
                                messages.append(str)
                            } else if let arr = value as? [String] {
                                messages.append(contentsOf: arr.filter { !$0.isEmpty })
                            }
                        }
                        if !messages.isEmpty {
                            return messages.joined(separator: "\n")
                        }
                    }
                }
                
                // Try OptionalDataContainer format: { "data": null, "code": 400, "message": "..." }
                if let dict = json as? [String: Any],
                   let message = dict["message"] as? String, !message.isEmpty {
                    return message
                }
                
                // Try simple "message" key at root level
                if let dict = json as? [String: Any],
                   let message = dict["message"] as? String {
                    return message
                }
                
                // Try array of error strings
                if let errors = json as? [String] {
                    return errors.joined(separator: "\n")
                }
                
                // Fallback: show status code
                return "Server error (Code: \(statusCode))"
            }
            return "Server error (Code: \(statusCode))"
        case .invalidURL:
            return "Invalid URL"
        case .cannotDecode:
            return "Failed to decode response"
        case .cannotEncode:
            return "Failed to encode request"
        case .maxRetriesExceeded:
            return "Request failed after multiple attempts"
        }
    }
    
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

// MARK: - User-facing message (single place for UI)
extension APIError {
    /// Returns a user-facing string for any error. Use when showing toasts/alerts.
    static func userFacingMessage(from error: Error) -> String {
        if let apiError = error as? APIError {
            return apiError.errorMessage
        }
        let text = error.localizedDescription
        return text.isEmpty ? "Something went wrong. Please try again." : text
    }
}
