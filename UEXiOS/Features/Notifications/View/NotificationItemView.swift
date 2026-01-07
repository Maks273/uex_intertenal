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
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(notification.formattedDate)
                    .customFont(font: .robotoRegular, size: .footnote)
                    .foregroundStyle(.white.opacity(0.6))
                
                if notification.isRead == false {
                    Circle()
                        .fill(Color.primaryBlue)
                        .frame(width: 6, height: 6)
                }
                
                Spacer()
            }
            
            Text(notification.title)
                .customFont(font: .robotoBold, size: .headline)
                .foregroundStyle(.primaryText)
            
            Text(notification.message)
                .customFont(font: .robotoRegular, size: .body)
                .foregroundStyle(.secondaryText)
            
            if let linkTitle = notification.linkTitle, let linkUrl = notification.linkUrl {
                Button {
                    onMarkAsRead()
                    // TODO: Handle link navigation
                } label: {
                    Text(linkTitle)
                        .customFont(font: .robotoRegular, size: .body)
                        .foregroundStyle(.primaryText)
                        .padding(.horizontal, 15)
                        .padding(.vertical, 10)
                        .background(.white.opacity(0.1))
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                }
            }
        }
        .padding(15)
        .background(.white.opacity(0.05))
        .clipShape(RoundedRectangle(cornerRadius: 15))
        .overlay(
            RoundedRectangle(cornerRadius: 15)
                .stroke(.white.opacity(0.1), lineWidth: 1)
        )
    }
}
