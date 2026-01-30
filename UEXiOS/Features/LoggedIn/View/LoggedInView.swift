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
    @EnvironmentObject private var router: Router
    @StateObject private var viewModel: LoggedInViewModel
    @State private var activeActionSheet: DashboardActionSheetItem?
    
    init(viewModel: LoggedInViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }
    
    var body: some View {
        ZStack(alignment: .bottom) {
            Image(.backgraundIc)
                .resizable()
                .ignoresSafeArea()
            
            VStack(alignment: .leading, spacing: 0) {
                if viewModel.selectedTab == .home {
                    HStack(alignment: .center, spacing: 5) {
                        Image(.logoIc)
                            .resizable()
                            .frame(width: 84, height: 30)
                        
                        Spacer()
                        
                        HStack(spacing: 10) {
                            HStack(spacing: 5) {
                                Button {
                                    router.push(.notifications(NotificationsViewModel(api: viewModel.api)))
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
                        }
                    }
                    .padding(.horizontal, 25)
                    .padding(.vertical, 17)
                    .background(Color(hex: "#00408A").opacity(0.15))
                    .padding(.top, 1)
                }
                
                ZStack {
                    Group {
                        switch viewModel.selectedTab {
                        case .home:
                            DashboardView(
                                viewModel: DashboardViewModel(api: viewModel.api),
                                activeActionSheet: $activeActionSheet
                            )
                        case .wallets:
                            CashWalletsView(viewModel: CashWalletsViewModel(api: viewModel.api))
                        case .transactions:
                            TransactionsView(viewModel: TransactionsViewModel(api: viewModel.api))
                        case .account:
                            AccountView(viewModel: viewModel)
                        }
                    }
                    .padding(.top, 15)
                }
            }
            
            if !shouldHideTabBar {
                TabBarView(selectedTab: $viewModel.selectedTab)
            }
            
            if activeActionSheet != nil {
                VisualEffectView(effect: UIBlurEffect(style: .systemUltraThinMaterialDark))
                    .ignoresSafeArea()
                    .transition(.opacity)
                
                DepositWithdrawSheetOverlay(activeActionSheet: $activeActionSheet) { screen in
                    switch screen {
                    case .depositCash:
                        router.push(.depositCashStart(DepositCashViewModel(api: viewModel.api)))
                    case .withdrawCash:
                        router.push(.withdrawCashStart(WithdrawCashViewModel(api: viewModel.api)))
                    case .sendCrypto:
                        router.push(.sendCryptoSelectCrypto(SendCryptoViewModel(api: viewModel.api)))
                    case .receiveCrypto:
                        router.push(.receiveCryptoStep1(ReceiveCryptoViewModel(api: viewModel.api)))
                    case .exchange:
                        router.push(.exchangeCreate(ExchangeViewModel(api: viewModel.api)))
                    }
                }
            }
        }
        .ignoresSafeArea(edges: .bottom)
        .task {
            await viewModel.prefetchHolds()
        }
    }

    private var shouldHideTabBar: Bool {
        if activeActionSheet != nil {
            return true
        }
        if viewModel.selectedTab == .account {
            return viewModel.accountFlowViewModel.showDisableTwoFactorConfirm
                || viewModel.accountFlowViewModel.showDisableFaceIdConfirm
                || viewModel.accountFlowViewModel.showLogoutConfirm
        }
        return false
    }
}

#Preview {
    LoggedInView(viewModel: LoggedInViewModel(api: MockApiManager(), windowManager: WindowManager()))
        .environmentObject(WindowManager())
        .environmentObject(ThemeManager())
}
