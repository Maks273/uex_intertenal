//
//  NotificationItemView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 07.01.2026.
//

import SwiftUI

struct NotificationItemView: View {
    let notification: NotificationModel
    let onMarkAsRead: () -> Void
    
    // Parse message to extract IP, Device, Location if available
    private var parsedDetails: (ip: String?, device: String?, location: String?) {
        let message = notification.message
        
        // Try to extract IP, Device, Location from message
        // Format might be: "IP: 176.37.158.256", "Device: Desktop", "Location: USA, Boston"
        var ip: String? = nil
        var device: String? = nil
        var location: String? = nil
        
        let lines = message.components(separatedBy: "\n")
        for line in lines {
            if line.contains("IP:") {
                ip = line.replacingOccurrences(of: "IP:", with: "").trimmingCharacters(in: .whitespaces)
            } else if line.contains("Device:") {
                device = line.replacingOccurrences(of: "Device:", with: "").trimmingCharacters(in: .whitespaces)
            } else if line.contains("Location:") {
                location = line.replacingOccurrences(of: "Location:", with: "").trimmingCharacters(in: .whitespaces)
            }
        }
        
        return (ip, device, location)
    }
    
    private var instructionText: String? {
        // Extract instruction text (usually after details)
        let message = notification.message
        let lines = message.components(separatedBy: "\n")
        
        // Find line that contains instruction (usually starts with "If" or similar)
        for line in lines {
            if line.lowercased().contains("if") || line.lowercased().contains("urgently") || line.lowercased().contains("change") {
                return line.trimmingCharacters(in: .whitespaces)
            }
        }
        
        // If no instruction found, return the last line that's not IP/Device/Location
        if let lastLine = lines.last, !lastLine.contains("IP:") && !lastLine.contains("Device:") && !lastLine.contains("Location:") {
            return lastLine.trimmingCharacters(in: .whitespaces)
        }
        
        return nil
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Date and unread indicator
            HStack(spacing: 6) {
                Text(notification.createdAt ?? "")
                    .customFont(font: .robotoRegular, size: .footnote)
                    .foregroundStyle(.secondaryText)
                
                if notification.isRead == false || notification.isRead == nil {
                    Circle()
                        .fill(Color.primaryBlue)
                        .frame(width: 6, height: 6)
                }
                
                Spacer()
            }
            
            // Title
            Text(notification.title)
                .customFont(font: .robotoBold, size: .headline)
                .foregroundStyle(.primaryText)
            
            // Display parsed details if available
            let details = parsedDetails
            if details.ip != nil || details.device != nil || details.location != nil {
                VStack(alignment: .leading, spacing: 4) {
                    if let ip = details.ip {
                        Text("IP: \(ip)")
                            .customFont(font: .robotoRegular, size: .body)
                            .foregroundStyle(.white)
                    }
                    
                    if let device = details.device {
                        Text("Device: \(device)")
                            .customFont(font: .robotoRegular, size: .body)
                            .foregroundStyle(.white)
                    }
                    
                    if let location = details.location {
                        Text("Location: \(location)")
                            .customFont(font: .robotoRegular, size: .body)
                            .foregroundStyle(.white)
                    }
                }
                
                // Display instruction text if available (only if we have parsed details)
                if let instruction = instructionText, !instruction.isEmpty {
                    Text(instruction)
                        .customFont(font: .robotoRegular, size: .body)
                        .foregroundStyle(.secondaryText)
                }
            } else {
                // Fallback to original message if parsing fails
                Text(notification.message)
                    .customFont(font: .robotoRegular, size: .body)
                    .foregroundStyle(.secondaryText)
            }
            
            // Action button
            if let linkTitle = notification.linkTitle, !linkTitle.isEmpty {
                Button {
                    onMarkAsRead()
                    // TODO: Handle link navigation
                } label: {
                    Text(linkTitle)
                        .customFont(font: .robotoRegular, size: .body)
                        .foregroundStyle(.primaryText)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(.white.opacity(0.1))
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                }
            }
        }
        .padding(15)
        .background(
            notification.isRead == true 
                ? Color.white.opacity(0.05) 
                : Color.white.opacity(0.08)
        )
    }
}

#Preview("Unread Notification") {
    NotificationItemView(
        notification: NotificationModel(
            id: 1,
            type: "green",
            title: "New login to your account",
            message: "IP: 176.37.158.256\nDevice: Desktop\nLocation: USA, Boston\nIf it wasn't you, urgently change your password or contact support.",
            isModal: false,
            linkTitle: "Go to account",
            linkUrl: "https://example.com",
            createdAt: "2026-01-04 20:57:38",
            isRead: false
        ),
        onMarkAsRead: {}
    )
    .padding()
    .background(.primaryBackground)
    .gradientBackground()
}

#Preview("Read Notification") {
    NotificationItemView(
        notification: NotificationModel(
            id: 2,
            type: "green",
            title: "New login to your account",
            message: "IP: 176.37.158.256\nDevice: Desktop\nLocation: USA, Boston\nIf it wasn't you, urgently change your password or contact support.",
            isModal: false,
            linkTitle: "Go to account",
            linkUrl: "https://example.com",
            createdAt: "2026-01-04 20:57:38",
            isRead: true
        ),
        onMarkAsRead: {}
    )
    .padding()
    .background(.primaryBackground)
    .gradientBackground()
}
