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
    
    init(viewModel: LoggedInViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
        _notificationsVM = StateObject(wrappedValue: NotificationsViewModel(api: viewModel.api))
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .center, spacing: 5) {
                Button {
                    presentSideMenu.toggle()
                } label: {
                    Image(presentSideMenu ? .closeIc : .menuIc)
                }
                
                Image(.logoIc)
                    .resizable()
                    .frame(width: 84, height: 30)
                
                Spacer()
                HStack(spacing: 10) {
                    HStack(spacing: 5) {
                        Button {
                            //TODO: Navigate to user profile
                        } label: {
                            Image(.personIcon)
                                .padding(.all, 3.0)
                                .background(.white.opacity(0.1))
                                .clipShape(Circle())
                                .frame(width: 35, height: 35)
                        }
                        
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
                    }
                    Toggle("", isOn: Binding(
                        get: { themeManager.colorScheme == .dark },
                        set: { _ in themeManager.toggle() }
                    ))
                    .toggleStyle(CustomThemeToggleStyle())
                    .labelsHidden()
                }
            }
            .padding(.horizontal, 25)
            .padding(.bottom, 17)
            .background(Color(hex: "#00408A").opacity(0.15))
            
            ZStack {
                Group {
                    switch viewModel.currentScreen {
                    case .dashboard:
                        DashboardView(viewModel: DashboardViewModel(api: viewModel.api))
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
        .navigationBarBackButtonHidden()
        .gradientBackground()
        .fullScreenCover(isPresented: $showNotifications) {
            NotificationsView(viewModel: notificationsVM, isPresented: $showNotifications)
        }
        .onChange(of: windowManager.currentWindow) { _, newValue in
            if newValue == .launch {
                presentSideMenu = false
            }
        }
    }
}
