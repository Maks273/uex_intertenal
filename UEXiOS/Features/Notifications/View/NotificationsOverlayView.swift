//
//  NotificationsOverlayView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 07.01.2026.
//

import SwiftUI

enum NotificationFilterType: String, CaseIterable {
    case all = "All"
    case request = "Request"
    case loans = "Loans"
    case staking = "Staking"
}

struct NotificationsView: View {
    @EnvironmentObject private var router: Router
    @StateObject private var viewModel: NotificationsViewModel
    
    init(viewModel: NotificationsViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            VStack(spacing: 0) {
                HStack {
                    Button {
                        router.pop()
                    } label: {
                        Image(.backIc)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 45, height: 45)
                    }
                    
                    Spacer()
                    
                    Text("Notifications")
                        .customFont(font: .robotoBold, size: .title3)
                        .foregroundStyle(.primaryText)
                    
                    Spacer()
                    
                    // Placeholder for balance
                    Image(.backIc)
                        .resizable()
                        .frame(width: 24, height: 24)
                        .opacity(0)
                }
                //.padding(.horizontal, 16)
                .padding(.vertical, 15)
                
                
                // Unread messages section
                HStack {
                    HStack(spacing: 8) {
                        Text("Unread messages")
                            .customFont(font: .robotoRegular, size: .body)
                            .foregroundStyle(.primaryText)
                        
                        if viewModel.unreadCount > 0 {
                            Text("\(viewModel.unreadCount)")
                                .customFont(font: .robotoBold, size: .footnote)
                                .foregroundStyle(.primaryText)
                                .frame(minWidth: 20, minHeight: 20)
                                .padding(.horizontal, 6)
                                .background(Color.primaryBlue)
                                .clipShape(Circle())
                        }
                        
                        Spacer()
                        
                        Button {
                            Task { await viewModel.markAllAsRead() }
                        } label: {
                            Text("Read All")
                                .customFont(font: .robotoRegular, size: .footnote)
                                .foregroundStyle(.primaryText)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(Color.clear)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .inset(by: 0.5)
                                        .stroke(Color.white.opacity(0.1), lineWidth: 1)
                                )
                        }
                        .disabled(viewModel.unreadCount <= 1)
                        .opacity(viewModel.unreadCount <= 1 ? 0.6 : 1.0)
                    }
                    .padding(.horizontal, 19.5)
                    .padding(.vertical, 12)
                }
                .frame(maxWidth: .infinity)
                .background(
                    RoundedRectangle(cornerRadius: 15)
                        .fill(Color.white.opacity(0.1))
                        .overlay(
                            RoundedRectangle(cornerRadius: 15)
                                .stroke(Color.white.opacity(0.05), lineWidth: 1)
                        )
                )
                
                
            }
            .padding(.horizontal, 16)
            .background(Color(hex: "#00408A").opacity(0.15))
            
            // Tab Bar
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(NotificationFilterType.allCases, id: \.self) { filter in
                        Button {
                            withAnimation {
                                viewModel.selectedFilter = filter
                            }
                        } label: {
                            HStack(spacing: 4) {
                                Text(filter.rawValue)
                                    .customFont(font: .robotoRegular, size: .body)
                                
                                let count = viewModel.notificationsCount
                                if count > 0 {
                                    Text("\(count)")
                                        .customFont(font: .robotoRegular, size: .body)
                                }
                            }
                            .foregroundStyle(viewModel.selectedFilter == filter ? .primaryText : .tertiaryText)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(viewModel.selectedFilter == filter ? .white.opacity(0.1) : .clear)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(viewModel.selectedFilter == filter ? Color.white.opacity(0.1) : Color.clear, lineWidth: 1)
                            )
                        }
                    }
                }
                .padding(.horizontal, 16)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(Color(hex: "#00408A").opacity(0.15))
            
            // Line under categories
            Rectangle()
                .fill(Color.white.opacity(0.1))
                .frame(height: 1)
            
            // List
            ScrollView {
                VStack(spacing: 0) {
                    if viewModel.displayNotifications.isEmpty && viewModel.loadingState == .success {
                        // Empty state
                        VStack(spacing: 8) {
                            Text("No notifications yet")
                                .customFont(font: .robotoBold, size: .headline)
                                .foregroundStyle(.primaryText)
                            
                            Text("Once you have notifications,\nthey'll show up here.")
                                .customFont(font: .robotoRegular, size: .body)
                                .foregroundStyle(.secondaryText)
                                .multilineTextAlignment(.center)
                        }
                        .padding(.vertical, 40)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else if viewModel.loadingState == .loading {
                        ProgressView()
                            .padding(.vertical, 40)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else {
                        ForEach(viewModel.displayNotifications) { notification in
                            NotificationItemView(notification: notification) {
                                Task {
                                    await viewModel.markAsRead(id: notification.id)
                                }
                            }
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .background(.primaryBackground)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .gradientBackground()
        .task {
            await viewModel.loadNotifications()
        }
        .navigationBarBackButtonHidden()
    }
}
