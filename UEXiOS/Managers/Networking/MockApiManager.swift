//
//  MockApiManager.swift
//  UEXiOS
//
//  Created by Maks Paidych on 12.08.2025.
//

import Foundation

class MockApiManager: APIManagerProtocol {
    var shouldThrowError = false
    
    func login(_ model: LoginRequest) async throws -> DataContainer<LoginResponse> {
        return DataContainer(data: LoginResponse(token: ""), status: true)
    }
    
    func logout() async throws -> NoContent {
        return NoContent()
    }
    
    func getLatestNotifications() async throws -> DataContainer<[NotificationModel]> {
        return DataContainer(
            data: [
                NotificationModel(
                    id: 1,
                    type: "green",
                    title: "New login to your account",
                    message: "IP: 176.37.158.256\nDevice: Desktop\nLocation: USA, Boston\n\nIf it wasn't you, urgently change your password or contact support.",
                    isModal: false,
                    linkTitle: "Go to account",
                    linkUrl: "/account",
                    createdAt: "2025-12-22",
                    isRead: false
                )
            ],
            status: true
        )
    }
    
    func getLatestModalNotification() async throws -> DataContainer<[NotificationModel]> {
        return DataContainer(
            data: [
                NotificationModel(
                    id: 2,
                    type: "green",
                    title: "Test",
                    message: "Test message",
                    isModal: true,
                    linkTitle: nil,
                    linkUrl: nil,
                    createdAt: "2026-01-04 20:57:38",
                    isRead: false
                )
            ],
            status: true
        )
    }
    
    func markNotificationAsRead(id: Int) async throws -> DataContainer<SuccessResponse> {
        return DataContainer(
            data: SuccessResponse(message: "Mark as read"),
            status: true
        )
    }
}

