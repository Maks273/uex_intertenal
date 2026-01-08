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
        // Prevent duplicate calls
        guard loadingState != .loading else { return }
        
        loadingState = .loading
        do {
            let response = try await api.getLatestNotifications()
            notifications = response.data
            // Debug: Print notification details
            for notification in notifications {
                print("Notification ID: \(notification.id), isRead: \(String(describing: notification.isRead)), createdAt: \(String(describing: notification.createdAt))")
            }
            unreadCount = notifications.filter { $0.isRead == false || $0.isRead == nil }.count
            print("Unread count: \(unreadCount)")
            loadingState = .success
        } catch {
            print("Error loading notifications: \(error)")
            loadingState = .failure
        }
    }
    
    func markAsRead(id: Int) async {
        do {
            _ = try await api.markNotificationAsRead(id: id)
            // Update local state immediately
            if let index = notifications.firstIndex(where: { $0.id == id }) {
                // Create updated notification with isRead = true
                let notification = notifications[index]
                let updatedNotification = NotificationModel(
                    id: notification.id,
                    type: notification.type,
                    title: notification.title,
                    message: notification.message,
                    isModal: notification.isModal,
                    linkTitle: notification.linkTitle,
                    linkUrl: notification.linkUrl,
                    createdAt: notification.createdAt,
                    isRead: true
                )
                notifications[index] = updatedNotification
                // Update unread count
                unreadCount = notifications.filter { $0.isRead == false || $0.isRead == nil }.count
            }
        } catch {
            print("Error marking notification as read: \(error)")
        }
    }
    
    func markAllAsRead() async {
        let unreadNotifications = notifications.filter { $0.isRead == false || $0.isRead == nil }
        
        // Mark all as read via API
        for notification in unreadNotifications {
            do {
                _ = try await api.markNotificationAsRead(id: notification.id)
            } catch {
                print("Error marking notification \(notification.id) as read: \(error)")
            }
        }
        
        // Update local state immediately
        for index in notifications.indices {
            if notifications[index].isRead == false || notifications[index].isRead == nil {
                let notification = notifications[index]
                notifications[index] = NotificationModel(
                    id: notification.id,
                    type: notification.type,
                    title: notification.title,
                    message: notification.message,
                    isModal: notification.isModal,
                    linkTitle: notification.linkTitle,
                    linkUrl: notification.linkUrl,
                    createdAt: notification.createdAt,
                    isRead: true
                )
            }
        }
        
        // Update unread count
        unreadCount = 0
    }
}

