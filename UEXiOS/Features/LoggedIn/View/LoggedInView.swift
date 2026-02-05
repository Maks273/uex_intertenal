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
    @State private var isFaceIdLocked = false
    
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

            // Global confirmations should appear above tab bar and on pushed screens too.
            if accountFlowViewModel.showDisableTwoFactorConfirm {
                ConfirmationBottomSheet(
                    title: "Disable 2-factor authentication?",
                    message: "To disable 2FA, please confirm with your authenticator code.",
                    primaryTitle: "Continue",
                    secondaryTitle: "Cancel",
                    isPrimaryDisabled: false,
                    onPrimary: {
                        accountFlowViewModel.showDisableTwoFactorConfirm = false
                        router.push(
                            .accountTwoFactorVerifyCode(
                                TwoFactorVerificationViewModel(
                                    api: viewModel.api,
                                    accountViewModel: accountFlowViewModel,
                                    purpose: .disable
                                )
                            )
                        )
                    },
                    onSecondary: {
                        accountFlowViewModel.showDisableTwoFactorConfirm = false
                    },
                    onTapOutside: {
                        accountFlowViewModel.showDisableTwoFactorConfirm = false
                    }
                )
            }

            if accountFlowViewModel.showDisableFaceIdConfirm {
                ConfirmationBottomSheet(
                    title: "Disable Face ID?",
                    message: "Are you sure you want to disable Face ID for this app?",
                    primaryTitle: "Disable",
                    secondaryTitle: "Cancel",
                    isPrimaryDisabled: false,
                    onPrimary: {
                        accountFlowViewModel.confirmDisableFaceId()
                    },
                    onSecondary: {
                        accountFlowViewModel.cancelDisableFaceId()
                    },
                    onTapOutside: {
                        accountFlowViewModel.cancelDisableFaceId()
                    }
                )
            }

            if accountFlowViewModel.showLogoutConfirm {
                ConfirmationBottomSheet(
                    title: "Log out",
                    message: "Are you sure you want to log out of your account?",
                    primaryTitle: "Log out",
                    secondaryTitle: "Cancel",
                    isPrimaryDisabled: viewModel.isLoggingOut,
                    onPrimary: {
                        Task {
                            await viewModel.logout()
                            accountFlowViewModel.cancelLogoutConfirmation()
                        }
                    },
                    onSecondary: {
                        accountFlowViewModel.cancelLogoutConfirmation()
                    },
                    onTapOutside: {
                        accountFlowViewModel.cancelLogoutConfirmation()
                    }
                )
            }

            // Face ID lock overlay (blur + block interaction) until authenticated.
            if isFaceIdLocked {
                VisualEffectView(effect: UIBlurEffect(style: .systemUltraThinMaterialDark))
                    .ignoresSafeArea()
                    .transition(.opacity)
                    .overlay {
                        VStack(spacing: 14) {
                            Text("Face ID required")
                                .customFont(font: .robotoBold, size: .title3)
                                .foregroundStyle(.primaryText)

                            Text("Unlock the app to continue.")
                                .customFont(font: .robotoRegular, size: .body)
                                .foregroundStyle(.primaryText.opacity(0.8))

                            Button {
                                authenticateWithFaceIdIfNeeded(force: true)
                            } label: {
                                Text(isAuthenticatingFaceId ? "Unlocking..." : "Unlock")
                                    .customFont(font: .robotoBold, size: .body)
                                    .foregroundStyle(.primaryText)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 12)
                                    .background(Color.primaryBlue.opacity(isAuthenticatingFaceId ? 0.4 : 1.0))
                                    .clipShape(RoundedRectangle(cornerRadius: 14))
                            }
                            .disabled(isAuthenticatingFaceId)
                            .padding(.horizontal, 32)
                        }
                        .padding(.bottom, 40)
                    }
                    .zIndex(10)
            }
        }
        .ignoresSafeArea(edges: .bottom)
        .toastable()
        .task {
            await viewModel.prefetchHolds()
        }
        .onChange(of: scenePhase) { _, newValue in
            // When the app becomes inactive (not always background), we still want to re-auth on return.
            // But ignore scene changes while Face ID prompt is already active to avoid loops.
            if isAuthenticatingFaceId { return }
            switch newValue {
            case .background:
                wasInBackground = true
                // Hide app content in App Switcher snapshot.
                isFaceIdLocked = accountFlowViewModel.isFaceIdEnabled
            case .inactive:
                wasInBackground = true
                // iOS takes the App Switcher snapshot around this moment.
                isFaceIdLocked = accountFlowViewModel.isFaceIdEnabled
            case .active:
                if wasInBackground {
                    wasInBackground = false
                    isFaceIdLocked = accountFlowViewModel.isFaceIdEnabled
                    authenticateWithFaceIdIfNeeded()
                }
            default:
                break
            }
        }
    }

    private func authenticateWithFaceIdIfNeeded(force: Bool = false) {
        guard accountFlowViewModel.isFaceIdEnabled == true else { return }
        guard !isAuthenticatingFaceId else { return }
        if !force, isFaceIdLocked == false { return }
        let context = LAContext()
        var error: NSError?
        guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) else {
            isFaceIdLocked = false
            return
        }
        
        isAuthenticatingFaceId = true
        context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: "Unlock with Face ID") { success, _ in
            DispatchQueue.main.async {
                isAuthenticatingFaceId = false
                if success {
                    isFaceIdLocked = false
                } else {
                    isFaceIdLocked = true
                }
            }
        }
    }

    private var shouldHideTabBar: Bool {
        if activeActionSheet != nil {
            return true
        }
        if !router.globalPath.isEmpty {
            return true
        }
        return isFaceIdLocked
            || accountFlowViewModel.showDisableTwoFactorConfirm
            || accountFlowViewModel.showDisableFaceIdConfirm
            || accountFlowViewModel.showLogoutConfirm
    }
}

#Preview {
    LoggedInView(viewModel: LoggedInViewModel(api: MockApiManager(), windowManager: WindowManager()))
        .environmentObject(WindowManager())
        .environmentObject(ThemeManager())
}
