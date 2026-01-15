//
//  FeedbackModels.swift
//  UEXiOS
//
//  Created by Maks Paidych on 15.01.2026.
//

import Foundation

struct FeedbackRequest: Encodable {
    let rating: Int
    let type: Int
    let description: String?
}

struct FeedbackCheckResponse: Decodable {
    let result: Bool
}

struct FeedbackResponse: Decodable {
    let id: Int
    let rating: Int
    let type: Int
    let userId: Int?
    let description: String?
    let createdAt: String?
    let updatedAt: String?
}

