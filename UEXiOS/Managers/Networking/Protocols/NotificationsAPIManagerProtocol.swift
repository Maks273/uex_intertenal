//
//  NotificationsAPIManagerProtocol.swift
//  UEXiOS
//
//  Created by Maks Paidych on 09.01.2026.
//

import Foundation

protocol NotificationsAPIManagerProtocol {
    func getLatestNotifications() async throws -> DataContainer<[NotificationModel]>
    func getLatestModalNotification() async throws -> DataContainer<[NotificationModel]>
    func markNotificationAsRead(id: Int) async throws -> DataContainer<SuccessResponse>
}

