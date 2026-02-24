//
//  LoggedInView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 01.12.2025.
//

import SwiftUI
import UserNotifications

struct LoggedInView: View {
    @EnvironmentObject private var themeManager: ThemeManager
    @EnvironmentObject private var windowManager: WindowManager
    @EnvironmentObject private var router: Router
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.toast) private var toast
    @StateObject private var viewModel: LoggedInViewModel
    @ObservedObject private var accountFlowViewModel: AccountFlowViewModel
    @State private var activeActionSheet: DashboardActionSheetItem?

    init(viewModel: LoggedInViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
        self.accountFlowViewModel = viewModel.accountFlowViewModel
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            backgroundView
            if viewModel.shouldShowLoadingOverlay {
                loadingOverlayView
            } else {
                mainContentStack
                if !shouldHideTabBar {
                    tabBarSection
                }
            }
            actionSheetOverlay
            faceIdLockOverlay
            confirmationSheets
        }
        .ignoresSafeArea(edges: .bottom)
        .toastable()
        .focusCancellable()
        .task { await viewModel.prefetchHolds() }
        .onChange(of: viewModel.shouldNavigateTo2FASetup) { _, shouldNavigate in
            guard shouldNavigate, viewModel.consume2FASetupNavigation() else { return }
            router.push(.accountTwoFactorQRCode(TwoFactorSetupViewModel(api: viewModel.api, accountViewModel: viewModel.accountFlowViewModel, canDismiss: false)))
        }
        .onChange(of: scenePhase) { _, newValue in
            viewModel.handleScenePhaseChange(newValue)
        }
        .onChange(of: viewModel.faceIdErrorMessage) { _, message in
            if let message {
                toast.show(type: .error, message: message)
                viewModel.clearFaceIdError()
            }
        }
        .onAppear(perform: requestNotificationPermissionIfNeeded)
        .onReceive(NotificationCenter.default.publisher(for: PushNotificationManager.deviceTokenDidUpdateNotification)) { _ in
            Task { await PushNotificationManager.shared.registerWithBackend(api: viewModel.api) }
        }
    }

    // MARK: - Subviews

    private var backgroundView: some View {
        Image(.backgraundIc)
            .resizable()
            .ignoresSafeArea()
    }

    private var loadingOverlayView: some View {
        VStack(spacing: 16) {
            TwoCircleSpinner(
                size: 48,
                lineWidth: 6,
                bgColor: Color.white.opacity(0.2),
                highlightColor: Color.primaryBlue
            )
            Text("Loading")
                .customFont(font: .robotoMedium, size: .title3)
                .foregroundStyle(.white)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var mainContentStack: some View {
        VStack(alignment: .leading, spacing: 0) {
            if viewModel.selectedTab == .home {
                homeHeaderView
            }
            tabContentView
        }
    }

    private var homeHeaderView: some View {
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

    @ViewBuilder
    private var tabContentView: some View {
        switch viewModel.selectedTab {
        case .home:
            DashboardView(
                viewModel: DashboardViewModel(api: viewModel.api),
                activeActionSheet: $activeActionSheet,
                onDepositCash: { handleActionSheetSelection(.depositCash) },
                onReceiveCrypto: { handleActionSheetSelection(.receiveCrypto) }
            )
            .padding(.top, 15)
        case .wallets:
            CashWalletsView(
                viewModel: CashWalletsViewModel(api: viewModel.api),
                accountFlowViewModel: accountFlowViewModel
            )
            .padding(.top, 15)
        case .transactions:
            TransactionsView(viewModel: TransactionsViewModel(api: viewModel.api))
                .padding(.top, 15)
        case .account:
            AccountView(viewModel: viewModel)
        }
    }

    private var tabBarSection: some View {
        TabBarView(selectedTab: $viewModel.selectedTab)
    }

    private var actionSheetOverlay: some View {
        Group {
            if activeActionSheet != nil {
                VisualEffectView(effect: UIBlurEffect(style: .systemUltraThinMaterialDark))
                    .ignoresSafeArea()
                    .transition(.opacity)
                DepositWithdrawSheetOverlay(activeActionSheet: $activeActionSheet, onSelect: handleActionSheetSelection)
            }
        }
    }

    @ViewBuilder
    private var faceIdLockOverlay: some View {
        if viewModel.isFaceIdLocked {
            ZStack {
                Color.primaryBackground
                    .ignoresSafeArea()
                VStack {
                    HStack {
                        Spacer()
                        Button {
                            accountFlowViewModel.requestLogoutConfirmation()
                        } label: {
                            Text("Log out")
                                .customFont(font: .robotoRegular, size: .body)
                                .foregroundStyle(Color.white)
                        }
                        .padding(.trailing, 20)
                        .padding(.top, 8)
                    }
                    Spacer()
                    Image(.logoIc)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 140, height: 140)
                    Spacer()
                    Button {
                        viewModel.authenticateWithFaceIdIfNeeded(force: true)
                    } label: {
                        Text(viewModel.isAuthenticatingFaceId ? "Unlocking..." : "Unlock")
                            .customFont(font: .robotoBold, size: .body)
                            .foregroundStyle(.primaryText)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Color.primaryBlue.opacity(viewModel.isAuthenticatingFaceId ? 0.5 : 1.0))
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                    .disabled(viewModel.isAuthenticatingFaceId)
                    .padding(.horizontal, 20)
                    .padding(.bottom, 28)
                }
            }
            .transition(.opacity)
            .zIndex(10)
        }
    }

    @ViewBuilder
    private var confirmationSheets: some View {
        if accountFlowViewModel.showDisableTwoFactorConfirm {
            disable2FAConfirmSheet
                .zIndex(20)
        }
        if accountFlowViewModel.showDisableFaceIdConfirm {
            disableFaceIdConfirmSheet
                .zIndex(20)
        }
        if accountFlowViewModel.showLogoutConfirm {
            logoutConfirmSheet
                .zIndex(20)
        }
    }

    private var disable2FAConfirmSheet: some View {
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
            onSecondary: { accountFlowViewModel.showDisableTwoFactorConfirm = false },
            onTapOutside: { accountFlowViewModel.showDisableTwoFactorConfirm = false }
        )
    }

    private var disableFaceIdConfirmSheet: some View {
        ConfirmationBottomSheet(
            title: "Disable Face ID?",
            message: "Are you sure you want to disable Face ID for this app?",
            primaryTitle: "Disable",
            secondaryTitle: "Cancel",
            isPrimaryDisabled: viewModel.isConfirmingDisableFaceId,
            onPrimary: { viewModel.confirmDisableFaceIdWithBiometrics() },
            onSecondary: { accountFlowViewModel.cancelDisableFaceId() },
            onTapOutside: { accountFlowViewModel.cancelDisableFaceId() }
        )
    }

    private var logoutConfirmSheet: some View {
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
            onSecondary: { accountFlowViewModel.cancelLogoutConfirmation() },
            onTapOutside: { accountFlowViewModel.cancelLogoutConfirmation() }
        )
    }

    // MARK: - Helpers

    private var shouldHideTabBar: Bool {
        if activeActionSheet != nil { return true }
        if !router.globalPath.isEmpty { return true }
        return viewModel.isFaceIdLocked
            || accountFlowViewModel.showDisableTwoFactorConfirm
            || accountFlowViewModel.showDisableFaceIdConfirm
            || accountFlowViewModel.showLogoutConfirm
            || accountFlowViewModel.showCompleteAccountSetupSheet
    }

    private func handleActionSheetSelection(_ screen: DashboardActionRoute) {
        let kycMessage = "KYC verification is required. Please complete verification in Account."
        switch screen {
        case .depositCash, .sendCrypto:
            if viewModel.requiresKycForDepositWithdraw {
                ToastManager.shared.show(type: .warning, message: kycMessage)
                return
            }
            if screen == .depositCash {
                router.push(.depositCashStart(DepositCashViewModel(api: viewModel.api, userEmail: accountFlowViewModel.user.email)))
            } else {
                router.push(.sendCryptoSelectCrypto(SendCryptoViewModel(api: viewModel.api)))
            }
        case .withdrawCash:
            if viewModel.requiresKycForDepositWithdraw {
                ToastManager.shared.show(type: .warning, message: kycMessage)
                return
            }
            router.push(.withdrawCashStart(WithdrawCashViewModel(api: viewModel.api, userEmail: accountFlowViewModel.user.email)))
        case .receiveCrypto:
            router.push(.receiveCryptoStep1(ReceiveCryptoViewModel(api: viewModel.api)))
        case .exchange:
            router.push(.exchangeCreate(ExchangeViewModel(api: viewModel.api)))
        case .photoLibrary, .camera, .fileManager, .gallery:
            break
        }
    }

    private func requestNotificationPermissionIfNeeded() {
        Task {
            try? await Task.sleep(nanoseconds: 800_000_000)
            let center = UNUserNotificationCenter.current()
            let settings = await center.notificationSettings()
            switch settings.authorizationStatus {
            case .notDetermined:
                _ = await PushNotificationManager.shared.requestPermissionIfNeeded()
                await PushNotificationManager.shared.registerWithBackend(api: viewModel.api)
            case .authorized, .provisional:
                await MainActor.run { UIApplication.shared.registerForRemoteNotifications() }
                await PushNotificationManager.shared.registerWithBackend(api: viewModel.api)
            default:
                break
            }
        }
    }
}
