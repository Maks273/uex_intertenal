//
//  LoggedInView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 01.12.2025.
//

import SwiftUI

struct LoggedInView: View {
    @EnvironmentObject private var themeManager: ThemeManager
    @EnvironmentObject private var windowManager: WindowManager
    @StateObject private var viewModel: LoggedInViewModel
    @StateObject private var notificationsVM: NotificationsViewModel
    @State private var presentSideMenu: Bool = false
    @State private var showNotifications: Bool = false
    @State private var activeActionSheet: DepositWithdrawActionSheet?
    @State private var isTabBarHidden: Bool = false
    @State private var isTopBarHidden: Bool = false
    
    init(viewModel: LoggedInViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
        _notificationsVM = StateObject(wrappedValue: NotificationsViewModel(api: viewModel.api))
    }
    
    var body: some View {
        let isExchangeScreen = viewModel.currentScreen == .exchange || viewModel.currentScreen == .receiveCrypto
        ZStack(alignment: .bottom) {
            VStack(alignment: .leading, spacing: 0) {
                if !isTopBarHidden && !isExchangeScreen {
                    HStack(alignment: .center, spacing: 5) {
                        /*Button {
                         presentSideMenu.toggle()
                         } label: {
                         Image(presentSideMenu ? .closeIc : .menuIc)
                         }*/
                        
                        Image(.logoIc)
                            .resizable()
                            .frame(width: 84, height: 30)
                            .frame(maxHeight: .infinity, alignment: .center)
                        
                        Spacer()
                        HStack(spacing: 10) {
                            HStack(spacing: 5) {
                                /*
                                 Button {
                                 //TODO: Navigate to user profile
                                 } label: {
                                 Image(.personIcon)
                                 .padding(.all, 3.0)
                                 .background(.white.opacity(0.1))
                                 .clipShape(Circle())
                                 .frame(width: 35, height: 35)
                                 }
                                 */
                                Button {
                                    if notificationsVM.loadingState == .idle {
                                        Task { await notificationsVM.loadNotifications() }
                                    }
                                    showNotifications = true
                                } label: {
                                    Image(.bellIc)
                                        .padding(.all, 7.5)
                                        .background(.white.opacity(0.1))
                                        .clipShape(Circle())
                                        .frame(width: 35, height: 35)
                                        .overlay(alignment: .topTrailing) {
                                            if viewModel.notificationsCount > 0 {
                                                Text("\(viewModel.notificationsCount)")
                                                    .customFont(font: .robotoBold, size: .body)
                                                    .foregroundStyle(.primaryText)
                                                    .padding(.horizontal, 6)
                                                    .background(Color.primaryBlue)
                                                    .clipShape(Circle())
                                            }
                                        }
                                }
                                .frame(maxHeight: .infinity, alignment: .center)
                            }
                            /*
                             Toggle("", isOn: Binding(
                             get: { themeManager.colorScheme == .dark },
                             set: { _ in themeManager.toggle() }
                             ))
                             .toggleStyle(CustomThemeToggleStyle())
                             .labelsHidden()
                             */
                        }
                    }
                    .padding(.horizontal, 25)
                    .padding(.vertical, 17)
                    .background(Color(hex: "#00408A").opacity(0.15))
                    .frame(height: 64, alignment: .center)
                }
                
                ZStack {
                    Group {
                        switch viewModel.currentScreen {
                        case .dashboard:
                            DashboardView(
                                viewModel: DashboardViewModel(api: viewModel.api),
                                activeActionSheet: $activeActionSheet
                            )
                        case .transactions:
                            TransactionsView(viewModel: TransactionsViewModel(api: viewModel.api))
                        case .sendCrypto:
                            EmptyView()
                        case .receiveCrypto:
                            ReceiveCryptoView(viewModel: ReceiveCryptoViewModel(api: viewModel.api))
                        case .exchange:
                            ExchangeView(viewModel: ExchangeViewModel(api: viewModel.api))
                        case .logout:
                            EmptyView()
                        }
                    }
                    .padding(.top, 15)
                    
                    SideMenu(isShowing: $presentSideMenu, content: AnyView(SideMenuView(presentSideMenu: $presentSideMenu, currentItem: $viewModel.currentScreen, viewModel: viewModel)))
                }
            }
            
            if !isTabBarHidden && !isExchangeScreen {
                TabBarView(selectedTab: $viewModel.currentScreen)
                    .ignoresSafeArea(edges: .bottom)
            }
            
            if activeActionSheet != nil {
                VisualEffectView(effect: UIBlurEffect(style: .systemUltraThinMaterialDark))
                    .ignoresSafeArea()
                    .transition(.opacity)
                
                DepositWithdrawSheetOverlay(
                    activeActionSheet: $activeActionSheet,
                    currentScreen: $viewModel.currentScreen
                )
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .ignoresSafeArea(edges: .bottom)
        .navigationBarBackButtonHidden()
        .background(
            Image(.backgraundIc)
                .resizable()
                .ignoresSafeArea()
        )
        .overlay {
            GeometryReader { proxy in
                Color.clear
                    .overlay(alignment: .top) {
                        if viewModel.currentScreen == .dashboard {
                            Color.black
                                .frame(height: proxy.safeAreaInsets.top)
                        }
                    }
                    .ignoresSafeArea()
            }
        }
        .fullScreenCover(isPresented: $showNotifications) {
            NotificationsView(viewModel: notificationsVM, isPresented: $showNotifications)
        }
        .onReceive(NotificationCenter.default.publisher(for: .hideTabBar)) { _ in
            isTabBarHidden = true
        }
        .onReceive(NotificationCenter.default.publisher(for: .showTabBar)) { _ in
            isTabBarHidden = false
        }
        .onReceive(NotificationCenter.default.publisher(for: .hideTopBar)) { _ in
            isTopBarHidden = true
        }
        .onReceive(NotificationCenter.default.publisher(for: .showTopBar)) { _ in
            isTopBarHidden = false
        }
        .onReceive(NotificationCenter.default.publisher(for: .navigateToDashboard)) { _ in
            viewModel.currentScreen = .dashboard
        }
        .onChange(of: windowManager.currentWindow) { _, newValue in
            if newValue == .launch {
                presentSideMenu = false
            }
        }
    }
}

#Preview {
    LoggedInView(viewModel: LoggedInViewModel(api: MockApiManager(), windowManager: WindowManager()))
        .environmentObject(WindowManager())
        .environmentObject(ThemeManager())
}
