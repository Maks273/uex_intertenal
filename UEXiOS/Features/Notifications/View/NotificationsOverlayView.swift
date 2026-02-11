//
//  NotificationsOverlayView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 07.01.2026.
//

import SwiftUI

// MARK: - Figma-aligned layout (adjust values to match Figma specs)
private enum NotificationsLayout {
    static let headerHorizontalPadding: CGFloat = DesignSystem.Spacing.l       // 16
    static let headerTopPadding: CGFloat = DesignSystem.Spacing.lg             // 15
    static let backButtonSize: CGFloat = 45
    static let placeholderIconSize: CGFloat = 24
    static let unreadCardHorizontalPadding: CGFloat = 19.5
    static let unreadCardVerticalPadding: CGFloat = DesignSystem.Spacing.m    // 12
    static let unreadCardCornerRadius: CGFloat = DesignSystem.Radius.xl       // 15
    static let unreadBadgeMinSize: CGFloat = 20
    static let unreadBadgeHorizontalPadding: CGFloat = 6
    static let readAllButtonHorizontalPadding: CGFloat = DesignSystem.Spacing.m
    static let readAllButtonVerticalPadding: CGFloat = 6
    static let readAllButtonCornerRadius: CGFloat = DesignSystem.Radius.l    // 12
    static let filterPillSpacing: CGFloat = DesignSystem.Spacing.s             // 8
    static let filterPillInnerSpacing: CGFloat = DesignSystem.Spacing.xs      // 4
    static let filterPillHorizontalPadding: CGFloat = DesignSystem.Spacing.m
    static let filterPillVerticalPadding: CGFloat = DesignSystem.Spacing.s
    static let filterPillCornerRadius: CGFloat = DesignSystem.Radius.xl       // 8
    static let filterBarHorizontalPadding: CGFloat = DesignSystem.Spacing.l
    static let filterBarVerticalPadding: CGFloat = DesignSystem.Spacing.sm  // 10
    static let dividerHeight: CGFloat = 1
    static let emptyStateVerticalPadding: CGFloat = 40
    static let emptyStateSpacing: CGFloat = DesignSystem.Spacing.s
    static let sectionBackgroundOpacity: Double = 0.15
    static let overlayOpacity: Double = DesignSystem.Opacity.soft             // 0.1
    static let strokeOpacity: Double = 0.05
    /// Figma: visible border on unread card and filter pills (lighter grey)
    static let borderOpacity: Double = 0.15
}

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
        ZStack(alignment: .top) {
            Image(.background2Ic)
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()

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
                                .frame(width: NotificationsLayout.backButtonSize, height: NotificationsLayout.backButtonSize)
                        }
                        
                        Spacer()
                        
                        Text("Notifications")
                            .customFont(font: .robotoBold, size: .title3)
                            .foregroundStyle(.primaryText)
                        
                        Spacer()
                        
                        Image(.backIc)
                            .resizable()
                            .frame(width: NotificationsLayout.placeholderIconSize, height: NotificationsLayout.placeholderIconSize)
                            .opacity(0)
                    }
                    .padding(.vertical, NotificationsLayout.headerTopPadding)
                    
                    HStack {
                        HStack(spacing: NotificationsLayout.filterPillSpacing) {
                            Text("Unread messages")
                                .customFont(font: .robotoBold, size: .headline)
                                .foregroundStyle(.primaryText)
                            
                            if viewModel.unreadCount > 0 {
                                Text("\(viewModel.unreadCount)")
                                    .customFont(font: .robotoBold, size: .body)
                                    .foregroundStyle(.primaryText)
                                    .frame(minWidth: NotificationsLayout.unreadBadgeMinSize, minHeight: NotificationsLayout.unreadBadgeMinSize)
                                    .padding(.horizontal, NotificationsLayout.unreadBadgeHorizontalPadding)
                                    .background(Color.primaryBlue)
                                    .clipShape(Circle())
                            }
                            
                            Spacer()
                            
                            Button {
                                Task { await viewModel.markAllAsRead() }
                            } label: {
                                Text("Read All")
                                    .customFont(font: .robotoRegular, size: .body)
                                    .foregroundStyle(.white)
                                    .padding(.horizontal, NotificationsLayout.readAllButtonHorizontalPadding)
                                    .padding(.vertical, NotificationsLayout.readAllButtonVerticalPadding)
                                    .background(Color.white.opacity(NotificationsLayout.overlayOpacity))
                                    .cornerRadius(NotificationsLayout.readAllButtonCornerRadius)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: NotificationsLayout.readAllButtonCornerRadius)
                                            .inset(by: 0.5)
                                            .stroke(Color.white.opacity(NotificationsLayout.borderOpacity), lineWidth: DesignSystem.Border.thin)
                                    )
                                
                            }
                            .disabled(viewModel.unreadCount <= 1)
                            .opacity(viewModel.unreadCount <= 1 ? 0.6 : 1.0)
                        }
                        .padding(.horizontal, NotificationsLayout.unreadCardHorizontalPadding)
                        .padding(.vertical, NotificationsLayout.unreadCardVerticalPadding)
                    }
                    .frame(maxWidth: .infinity)
                    .background(
                        RoundedRectangle(cornerRadius: NotificationsLayout.unreadCardCornerRadius)
                            .fill(Color.white.opacity(NotificationsLayout.overlayOpacity))
                            .overlay(
                                RoundedRectangle(cornerRadius: NotificationsLayout.unreadCardCornerRadius)
                                    .stroke(Color.white.opacity(NotificationsLayout.borderOpacity), lineWidth: DesignSystem.Border.thin)
                            )
                    )
                }
                .padding(.horizontal, NotificationsLayout.headerHorizontalPadding)
                
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: NotificationsLayout.filterPillSpacing) {
                        ForEach(NotificationFilterType.allCases, id: \.self) { filter in
                            Button {
                                withAnimation {
                                    viewModel.selectedFilter = filter
                                }
                            } label: {
                                HStack(spacing: NotificationsLayout.filterPillInnerSpacing) {
                                    Text(filter.rawValue)
                                        .customFont(font: .robotoRegular, size: .headline)
                                    
                                    let count = viewModel.notificationsCount
                                    if count > 0 {
                                        Text("\(count)")
                                            .customFont(font: .robotoRegular, size: .headline)
                                    }
                                }
                                .foregroundStyle(viewModel.selectedFilter == filter ? .primaryText : .tertiaryText)
                                .padding(.horizontal, NotificationsLayout.filterPillHorizontalPadding)
                                .padding(.vertical, NotificationsLayout.filterPillVerticalPadding)
                                .background(viewModel.selectedFilter == filter ? Color.white.opacity(NotificationsLayout.overlayOpacity) : Color.clear)
                                .clipShape(RoundedRectangle(cornerRadius: NotificationsLayout.filterPillCornerRadius))
                                .overlay(
                                    RoundedRectangle(cornerRadius: NotificationsLayout.filterPillCornerRadius)
                                        .stroke(Color.white.opacity(NotificationsLayout.borderOpacity), lineWidth: DesignSystem.Border.thin)
                                )
                            }
                        }
                    }
                    .padding(.horizontal, NotificationsLayout.filterBarHorizontalPadding)
                }
                .padding(.vertical, NotificationsLayout.filterBarVerticalPadding)
                
                // Divider
                Rectangle()
                    .fill(Color.white.opacity(NotificationsLayout.overlayOpacity))
                    .frame(height: NotificationsLayout.dividerHeight)
                
                // List
                ScrollView {
                    VStack(spacing: 0) {
                        if viewModel.displayNotifications.isEmpty && viewModel.loadingState == .success {
                            VStack(spacing: NotificationsLayout.emptyStateSpacing) {
                                Text("No notifications yet")
                                    .customFont(font: .robotoBold, size: .headline)
                                    .foregroundStyle(.primaryText)
                                
                                Text("Once you have notifications,\nthey'll show up here.")
                                    .customFont(font: .robotoRegular, size: .headline)
                                    .foregroundStyle(.primaryText)
                                    .multilineTextAlignment(.center)
                            }
                            .padding(.vertical, NotificationsLayout.emptyStateVerticalPadding)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                        } else if viewModel.loadingState == .loading {
                            ProgressView()
                                .padding(.vertical, NotificationsLayout.emptyStateVerticalPadding)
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
            .padding(.top)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .task {
            await viewModel.loadNotifications()
        }
        .navigationBarBackButtonHidden()
    }
}

#Preview {
    NotificationsView(viewModel: NotificationsViewModel(api: MockApiManager()))
        .environmentObject(Router())
}
