//
//  LoggedInView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 01.12.2025.
//

import SwiftUI
import LocalAuthentication
import UserNotifications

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
    @State private var isConfirmingDisableFaceId = false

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
                    case .depositCash, .sendCrypto:
                        if !accountFlowViewModel.isKycTier1Passed {
                            ToastManager.shared.show(type: .warning, message: "KYC verification is required. Please complete verification in Account.")
                            return
                        }
                        if screen == .depositCash {
                            router.push(.depositWebView)
                        } else {
                            router.push(.sendCryptoSelectCrypto(SendCryptoViewModel(api: viewModel.api)))
                        }
                    case .withdrawCash:
                        if !accountFlowViewModel.isKycTier1Passed {
                            ToastManager.shared.show(type: .warning, message: "KYC verification is required. Please complete verification in Account.")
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
            }

            // Face ID lock overlay (Binance-like): hide content + block interaction.
            if isFaceIdLocked {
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
                            authenticateWithFaceIdIfNeeded(force: true)
                        } label: {
                            Text(isAuthenticatingFaceId ? "Unlocking..." : "Unlock")
                                .customFont(font: .robotoBold, size: .body)
                                .foregroundStyle(.primaryText)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(Color.primaryBlue.opacity(isAuthenticatingFaceId ? 0.5 : 1.0))
                                .clipShape(RoundedRectangle(cornerRadius: 14))
                        }
                        .disabled(isAuthenticatingFaceId)
                        .padding(.horizontal, 20)
                        .padding(.bottom, 28)
                    }
                }
                .transition(.opacity)
                .zIndex(10)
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
                .zIndex(20)
            }

            if accountFlowViewModel.showDisableFaceIdConfirm {
                ConfirmationBottomSheet(
                    title: "Disable Face ID?",
                    message: "Are you sure you want to disable Face ID for this app?",
                    primaryTitle: "Disable",
                    secondaryTitle: "Cancel",
                    isPrimaryDisabled: isConfirmingDisableFaceId,
                    onPrimary: {
                        confirmDisableFaceIdWithBiometrics()
                    },
                    onSecondary: {
                        accountFlowViewModel.cancelDisableFaceId()
                    },
                    onTapOutside: {
                        accountFlowViewModel.cancelDisableFaceId()
                    }
                )
                .zIndex(20)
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
                .zIndex(20)
            }
        }
        .ignoresSafeArea(edges: .bottom)
        .toastable()
        .focusCancellable()
        .task {
            await viewModel.prefetchHolds()
        }
        .onChange(of: scenePhase) { _, newValue in
            if isAuthenticatingFaceId || isConfirmingDisableFaceId { return }
            switch newValue {
            case .background:
                wasInBackground = true
                isFaceIdLocked = accountFlowViewModel.isFaceIdEnabled
            case .inactive:
                break
            case .active:
                PushNotificationManager.shared.clearBadge()
                if wasInBackground {
                    wasInBackground = false
                    isFaceIdLocked = accountFlowViewModel.isFaceIdEnabled
                    authenticateWithFaceIdIfNeeded()
                }
            default:
                break
            }
        }
        .onAppear {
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
        .onReceive(NotificationCenter.default.publisher(for: PushNotificationManager.deviceTokenDidUpdateNotification)) { _ in
            Task {
                await PushNotificationManager.shared.registerWithBackend(api: viewModel.api)
            }
        }
    }

    private func confirmDisableFaceIdWithBiometrics() {
        guard !isConfirmingDisableFaceId else { return }
        let context = LAContext()
        var error: NSError?
        guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) else {
            ToastManager.shared.show(type: .error, message: "Face ID is not available on this device.")
            return
        }

        isConfirmingDisableFaceId = true
        context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: "Confirm to disable Face ID") { success, _ in
            DispatchQueue.main.async {
                isConfirmingDisableFaceId = false
                if success {
                    accountFlowViewModel.confirmDisableFaceId()
                } else {
                    ToastManager.shared.show(type: .error, message: "Face ID verification failed.")
                }
            }
        }
    }

    private func authenticateWithFaceIdIfNeeded(force: Bool = false) {
        guard accountFlowViewModel.isFaceIdEnabled == true else { return }
        guard !isAuthenticatingFaceId else { return }
        if !force, isFaceIdLocked == false { return }
        let context = LAContext()
        var error: NSError?
        // Prefer `.deviceOwnerAuthentication` to allow passcode fallback and avoid lockouts.
        // If biometrics are unavailable, disable Face ID to prevent infinite re-locks.
        guard context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error) else {
            accountFlowViewModel.setFaceIdEnabled(false)
            ToastManager.shared.show(type: .error, message: "Face ID is not available on this device.")
            isFaceIdLocked = false
            return
        }
        
        isAuthenticatingFaceId = true
        context.evaluatePolicy(.deviceOwnerAuthentication, localizedReason: "Unlock") { success, _ in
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
