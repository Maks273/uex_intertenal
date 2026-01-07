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
}

struct NotificationsOverlayView: View {
    @Binding var isPresented: Bool
    @StateObject private var viewModel: NotificationsViewModel
    @State private var selectedFilter: NotificationFilterType = .all
    @State private var scrollOffset: CGFloat = 0
    
    init(isPresented: Binding<Bool>, viewModel: NotificationsViewModel) {
        _isPresented = isPresented
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    private func count(for filter: NotificationFilterType) -> Int {
        switch filter {
        case .all:
            return viewModel.notifications.count
        case .request:
            // Backend doesn't expose categorization in the provided payload; keep 0 for now.
            return 0
        case .loans:
            // Backend doesn't expose categorization in the provided payload; keep 0 for now.
            return 0
        }
    }
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.4)
                .ignoresSafeArea()
                .onTapGesture {
                    isPresented = false
                }
            
            VStack(spacing: 0) {
                // Header
                VStack(spacing: 0) {
                    HStack(spacing: 10) {
                        Text("Notifications")
                            .customFont(font: .robotoBold, size: .title3)
                            .foregroundStyle(.primaryText)
                        
                        if viewModel.unreadCount > 0 {
                            Text("\(viewModel.unreadCount)")
                                .customFont(font: .robotoBold, size: .footnote)
                                .foregroundStyle(.primaryText)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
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
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(Color(hex: "#00408A").opacity(0.15))
                    
                    // White line under header
                    Rectangle()
                        .fill(Color.white.opacity(0.1))
                        .frame(height: 1)
                }
                
                // Tab Bar
                HStack(spacing: 0) {
                    Button {
                        withAnimation {
                            let currentIndex = NotificationFilterType.allCases.firstIndex(of: selectedFilter) ?? 0
                            if currentIndex > 0 {
                                let prevIndex = currentIndex - 1
                                selectedFilter = NotificationFilterType.allCases[prevIndex]
                            }
                        }
                    } label: {
                        Image(.backIc)
                            .resizable()
                            .frame(width: 20, height: 20)
                    }
                    .disabled(selectedFilter == .all)
                    .opacity(selectedFilter == .all ? 0.5 : 1.0)
                    
                    ScrollViewReader { proxy in
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(NotificationFilterType.allCases, id: \.self) { filter in
                                    Button {
                                        withAnimation {
                                            selectedFilter = filter
                                        }
                                    } label: {
                                        HStack(spacing: 4) {
                                            Text(filter.rawValue)
                                                .customFont(font: .robotoRegular, size: .body)
                                            
                                            let c = count(for: filter)
                                            if c > 0 {
                                                Text("\(c)")
                                                    .customFont(font: .robotoRegular, size: .body)
                                            }
                                        }
                                        .foregroundStyle(selectedFilter == filter ? .primaryText : .tertiaryText)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 8)
                                        .background(selectedFilter == filter ? .white.opacity(0.1) : .clear)
                                        .clipShape(RoundedRectangle(cornerRadius: 8))
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 8)
                                                .stroke(selectedFilter == filter ? Color.white.opacity(0.1) : Color.clear, lineWidth: 1)
                                        )
                                    }
                                    .id(filter)
                                }
                            }
                            .padding(.horizontal, 8)
                        }
                        .onChange(of: selectedFilter) { _, newValue in
                            withAnimation {
                                proxy.scrollTo(newValue, anchor: .center)
                            }
                        }
                    }
                    
                    Button {
                        withAnimation {
                            let currentIndex = NotificationFilterType.allCases.firstIndex(of: selectedFilter) ?? 0
                            if currentIndex < NotificationFilterType.allCases.count - 1 {
                                let nextIndex = currentIndex + 1
                                selectedFilter = NotificationFilterType.allCases[nextIndex]
                            }
                        }
                    } label: {
                        Image(.arrowForwardIc)
                            .resizable()
                            .frame(width: 20, height: 20)
                    }
                    .disabled(selectedFilter == .loans)
                    .opacity(selectedFilter == .loans ? 0.5 : 1.0)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .background(Color(hex: "#00408A").opacity(0.15))
                
                // List
                PaddedScrollView(verticalPadding: 12, horizontalPadding: 12) {
                    VStack(spacing: 12) {
                        if selectedFilter == .request || selectedFilter == .loans {
                            // Empty state for Request and Loans
                            Text("No notifications")
                                .customFont(font: .robotoRegular, size: .headline)
                                .foregroundStyle(.tertiaryText)
                                .padding(.vertical, 24)
                                .frame(maxWidth: .infinity)
                        } else if viewModel.notifications.isEmpty && viewModel.loadingState == .success {
                            Text("No notifications")
                                .customFont(font: .robotoRegular, size: .headline)
                                .foregroundStyle(.tertiaryText)
                                .padding(.vertical, 24)
                                .frame(maxWidth: .infinity)
                        } else {
                            ForEach(viewModel.notifications) { notification in
                                NotificationItemView(notification: notification) {
                                    Task { await viewModel.markAsRead(id: notification.id) }
                                }
                            }
                        }
                    }
                }
                .frame(maxHeight: 500)
            }
            .background(.primaryBackground)
            .clipShape(RoundedRectangle(cornerRadius: 15))
            .overlay(
                RoundedRectangle(cornerRadius: 15)
                    .stroke(.white.opacity(0.1), lineWidth: 1)
            )
            .padding(.horizontal, 12)
            .task {
                await viewModel.loadNotifications()
            }
        }
        .transition(.opacity)
    }
}

#Preview {
    ZStack {
        Color.black
            .ignoresSafeArea()
        NotificationsOverlayView(
            isPresented: .constant(true),
            viewModel: NotificationsViewModel(api: MockApiManager())
        )
    }
}
