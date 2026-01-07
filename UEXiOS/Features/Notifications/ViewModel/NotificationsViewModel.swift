//
//  NotificationsViewModel.swift
//  UEXiOS
//
//  Created by Maks Paidych on 07.01.2026.
//

import Foundation
import Combine

@MainActor
class NotificationsViewModel: ObservableObject {
    @Published var notifications: [NotificationModel] = []
    @Published var loadingState: LoadingState = .idle
    @Published var unreadCount: Int = 0
    
    let api: APIManagerProtocol
    
    init(api: APIManagerProtocol) {
        self.api = api
    }
    
    func loadNotifications() async {
        // Prevent duplicate calls when overlay preloads + .task triggers.
        if loadingState == .loading { return }
        if loadingState == .success, !notifications.isEmpty { return }
        
        loadingState = .loading
        do {
            let response = try await api.getLatestNotifications()
            notifications = response.data
            unreadCount = notifications.filter { $0.isRead == false }.count
            loadingState = .success
        } catch {
            print("Error loading notifications: \(error)")
        }
    }
    
    func markAsRead(id: Int) async {
        do {
            _ = try await api.markNotificationAsRead(id: id)
            // Update local state
            if let index = notifications.firstIndex(where: { $0.id == id }) {
                var updatedNotification = notifications[index]
                // Create a new notification with isRead = true
                // Since Notification is a struct, we need to handle this differently
                // For now, just reload notifications
                await loadNotifications()
            }
        } catch {
            print("Error marking notification as read: \(error)")
        }
    }
    
    func markAllAsRead() async {
        let unreadNotifications = notifications.filter { $0.isRead == false }
        for notification in unreadNotifications {
            await markAsRead(id: notification.id)
        }
    }
}

