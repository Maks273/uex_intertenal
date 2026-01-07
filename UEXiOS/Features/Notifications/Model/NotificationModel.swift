//
//  Notification.swift
//  UEXiOS
//
//  Created by Maks Paidych on 07.01.2026.
//

import Foundation

struct NotificationModel: Codable, Identifiable {
    let id: Int
    let type: String
    let title: String
    let message: String
    let isModal: Bool?
    let linkTitle: String?
    let linkUrl: String?
    let createdAt: String?
    let isRead: Bool?
    
    enum CodingKeys: String, CodingKey {
        case id
        case type
        case title
        case message
        case isModal = "is_modal"
        case linkTitle = "link_title"
        case linkUrl = "link_url"
        case createdAt = "created_at"
        case isRead = "is_read"
    }
    
    var formattedDate: String {
        guard let createdAt, !createdAt.isEmpty else { return "" }
        
        let input = DateFormatter()
        input.locale = Locale(identifier: "en_US_POSIX")
        input.dateFormat = "yyyy-MM-dd HH:mm:ss"
        
        let output = DateFormatter()
        output.locale = Locale(identifier: "en_US_POSIX")
        output.dateFormat = "MM/dd/yyyy"
        
        if let date = input.date(from: createdAt) {
            return output.string(from: date)
        }
        // Fallback if backend changes format
        return createdAt
    }
}

