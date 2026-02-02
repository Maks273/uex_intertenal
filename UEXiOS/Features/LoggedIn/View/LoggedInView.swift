//
//  LoggedInView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 01.12.2025.
//

import SwiftUI
import LocalAuthentication

struct LoggedInView: View {
    @EnvironmentObject private var themeManager: ThemeManager
    @EnvironmentObject private var windowManager: WindowManager
    @EnvironmentObject private var router: Router
    @Environment(\.scenePhase) private var scenePhase
    @StateObject private var viewModel: LoggedInViewModel
    @ObservedObject private var accountFlowViewModel: AccountFlowViewModel
    @State private var activeActionSheet: DashboardActionSheetItem?
    @State private var wasInBackground = false
    @State private var isAuthenticatingFaceId = false
    
    init(viewModel: LoggedInViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
        self.accountFlowViewModel = viewModel.accountFlowViewModel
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
                    switch viewModel.selectedTab {
                    case .home:
                        DashboardView(
                            viewModel: DashboardViewModel(api: viewModel.api),
                            activeActionSheet: $activeActionSheet
                        )
                        .padding(.top, 15)
                    case .wallets:
                        CashWalletsView(viewModel: CashWalletsViewModel(api: viewModel.api))
                            .padding(.top, 15)
                    case .transactions:
                        TransactionsView(viewModel: TransactionsViewModel(api: viewModel.api))
                            .padding(.top, 15)
                    case .account:
                        AccountView(viewModel: viewModel)
                    }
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
        .onChange(of: scenePhase) { _, newValue in
            switch newValue {
            case .background:
                wasInBackground = true
            case .active:
                if wasInBackground {
                    wasInBackground = false
                    authenticateWithFaceIdIfNeeded()
                }
            default:
                break
            }
        }
    }

    private func authenticateWithFaceIdIfNeeded() {
        guard accountFlowViewModel.profile.isFaceIdEnabled else { return }
        guard !isAuthenticatingFaceId else { return }

        let context = LAContext()
        var error: NSError?
        let canEvaluate = context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error)
        guard canEvaluate else { return }

        isAuthenticatingFaceId = true
        context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: "Unlock with Face ID") { _, _ in
            DispatchQueue.main.async {
                isAuthenticatingFaceId = false
            }
        }
    }

    private var shouldHideTabBar: Bool {
        if activeActionSheet != nil {
            return true
        }
        if viewModel.selectedTab == .account {
            return accountFlowViewModel.showDisableTwoFactorConfirm
                || accountFlowViewModel.showDisableFaceIdConfirm
                || accountFlowViewModel.showLogoutConfirm
        }
        return false
    }
}

#Preview {
    LoggedInView(viewModel: LoggedInViewModel(api: MockApiManager(), windowManager: WindowManager()))
        .environmentObject(WindowManager())
        .environmentObject(ThemeManager())
}
