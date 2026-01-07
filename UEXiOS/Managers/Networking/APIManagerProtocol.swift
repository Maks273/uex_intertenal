//
//  APIManagerProtocol.swift
//  UEXiOS
//
//  Created by Maks Paidych on 07.08.2025.
//

import Foundation

protocol APIManagerProtocol {
    func login(_ model: LoginRequest) async throws -> DataContainer<LoginResponse>
    func logout() async throws -> NoContent
    func getLatestNotifications() async throws -> DataContainer<[NotificationModel]>
    func getLatestModalNotification() async throws -> DataContainer<[NotificationModel]>
    func markNotificationAsRead(id: Int) async throws -> DataContainer<SuccessResponse>
}
