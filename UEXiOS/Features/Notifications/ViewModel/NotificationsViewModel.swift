//
//  NotificationsViewModel.swift
//  UEXiOS
//
//  Created by Maks Paidych on 07.01.2026.
//

import Foundation
import Combine

@MainActor class NotificationsViewModel: ObservableObject {
    @Published private(set) var notifications: [NotificationModel] = []
    @Published private(set) var loadingState: LoadingState = .idle
    @Published private(set) var unreadCount: Int = 0
    @Published var selectedFilter: NotificationFilterType = .all
    
    let api: APIManagerProtocol
    
    var displayNotifications: [NotificationModel] {
        switch selectedFilter {
        case .all:
            return notifications
        case .request:
            // Filter by type or message content - adjust based on actual API response
            return notifications.filter { $0.type.lowercased().contains("request") }
        case .loans:
            return notifications.filter { $0.type.lowercased().contains("loan") }
        case .staking:
            return notifications.filter { $0.type.lowercased().contains("staking") }
        }
    }
    
     
    var notificationsCount: Int {
        let notifications = displayNotifications
        if selectedFilter == .all {
            // For "All", show count of unread notifications
            return notifications.filter { $0.isRead == false || $0.isRead == nil }.count
        } else {
            // For other filters, show total count
            return notifications.count
        }
    }
    
    init(api: APIManagerProtocol) {
        self.api = api
    }
    
    func loadNotifications() async {
        guard loadingState != .loading else { return }
        
        loadingState = .loading
        do {
            let response = try await api.getLatestNotifications()
            notifications = response.data
            unreadCount = notifications.filter { $0.isRead == false || $0.isRead == nil }.count
            loadingState = .success
        } catch {
            loadingState = .failure
        }
    }
    
    func markAsRead(id: Int) async {
        do {
            _ = try await api.markNotificationAsRead(id: id)
            if let index = notifications.firstIndex(where: { $0.id == id }) {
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
                unreadCount = notifications.filter { $0.isRead == false || $0.isRead == nil }.count
            }
        } catch {
            print("Error marking notification as read: \(error)")
        }
    }
    
    func markAllAsRead() async {
        let unreadNotifications = notifications.filter { $0.isRead == false || $0.isRead == nil }
        
        for notification in unreadNotifications {
            do {
                _ = try await api.markNotificationAsRead(id: notification.id)
            } catch {
                print("Error marking notification \(notification.id) as read: \(error)")
            }
        }
        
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
        unreadCount = 0
    }
}

