//
//  AccountView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 29.01.2026.
//

import SwiftUI

struct AccountView: View {
    @EnvironmentObject private var router: Router
    @EnvironmentObject private var themeManager: ThemeManager
    @ObservedObject private var loggedInViewModel: LoggedInViewModel
    @ObservedObject private var accountViewModel: AccountFlowViewModel

    init(viewModel: LoggedInViewModel) {
        self.loggedInViewModel = viewModel
        self.accountViewModel = viewModel.accountFlowViewModel
    }

    private var showAnyOverlay: Bool {
        accountViewModel.showDisableTwoFactorConfirm
            || accountViewModel.showDisableFaceIdConfirm
            || accountViewModel.showLogoutConfirm
    }

    var body: some View {
            GeometryReader { geometry in
                let bottomInset = geometry.safeAreaInsets.bottom + 100
                ZStack(alignment: .top) {
                    Image(.background2Ic)
                        .resizable()
                        .scaledToFill()
                        .ignoresSafeArea()

                    if loggedInViewModel.isLoadingUserData && accountViewModel.fullName.isEmpty {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            .scaleEffect(1.5)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else {
                        PaddedScrollView(verticalPadding: 0, horizontalPadding: 20) {
                            VStack(spacing: 16) {
                                AccountHeaderCardView(
                                    viewModel: accountViewModel,
                                    name: accountViewModel.fullName,
                                    accountId: accountViewModel.accountId,
                                    onTap: {
                                        router.push(.accountInformation(accountViewModel))
                                    },
                                    onCopyAddress: {
                                        accountViewModel.copyAddress()
                                    }
                                )


                                HStack(spacing: 10) {
                                    AccountStatusPillView(
                                        title: accountViewModel.kycStatus == .verified ? "KYC Verified" : "KYC Not Passed",
                                        isActive: accountViewModel.kycStatus == .verified
                                    )
                                    AccountStatusPillView(
                                        title: "2FA",
                                        isActive: accountViewModel.user.profile?.is2faEnabled ?? false
                                    )
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)

                                VStack(alignment: .leading, spacing: 12) {
                                    AccountSectionHeaderView(title: "Security")

                                    AccountSettingsRow(title: "Email", value:  accountViewModel.user.email ?? "", hideArrow: true) {
                                        //router.push(.accountChangeEmail(ChangeEmailViewModel(oldEmail: accountViewModel.user.email ?? "")))
                                    }

                                    AccountSettingsRow(title: "Password", value: "••••••••••") {
                                        router.push(.accountChangePassword(ChangePasswordViewModel()))
                                    }

                                    AccountSettingsRow(title: "KYC Verifications", value: nil) {
                                        router.push(.accountKycVerification(KycVerificationViewModel()))
                                    }

                                    AccountToggleRow(
                                        title: "2-factor Authentication",
                                        isOn: Binding(
                                            get: { accountViewModel.user.profile?.is2faEnabled ?? false },
                                            set: { newValue in
                                                if newValue {
                                                    router.push(
                                                        .accountTwoFactorSettings(
                                                            TwoFactorSettingsViewModel(
                                                                api: loggedInViewModel.api,
                                                                accountViewModel: accountViewModel
                                                            )
                                                        )
                                                    )
                                                } else {
                                                    accountViewModel.showDisableTwoFactorConfirm = true
                                                }
                                            }
                                        )
                                    )

                                    AccountToggleRow(
                                        title: "Face ID enabled",
                                        isOn: Binding(
                                            get: { UserDefaults.standard.bool(forKey: "faceIdEnabled") },
                                            set: { accountViewModel.requestFaceIdToggleChange($0) }
                                        )
                                    )
                                }

                                VStack(alignment: .leading, spacing: 12) {
                                    AccountSectionHeaderView(title: "Other settings")

                                    AccountSettingsRow(title: "Language", value: accountViewModel.selectedLanguage) {}

                                    HStack(spacing: 10) {
                                        Text("Interface theme")
                                            .customFont(font: .robotoBold, size: .headline)
                                            .foregroundStyle(.primaryText)
                                        Spacer()
                                        HStack(spacing: 10) {
                                            Text(themeManager.colorScheme == .dark ? "Dark" : "Light")
                                                .customFont(font: .robotoRegular, size: .body)
                                                .foregroundStyle(.primaryText)
                                            Toggle("", isOn: Binding(
                                                get: { themeManager.colorScheme == .dark },
                                                set: { _ in themeManager.toggle() }
                                            ))
                                            .toggleStyle(CustomThemeToggleStyle())
                                        }
                                    }
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 14)
                                    .background(Color.white.opacity(0.08))
                                    .clipShape(RoundedRectangle(cornerRadius: 16))

                                    AccountSettingsRow(title: "Log out", value: nil) {
                                        accountViewModel.requestLogoutConfirmation()
                                    }
                                    .padding(.vertical, 15)
                                }
                                .padding(.bottom, bottomInset)
                            }
                        }
                        .padding(.top, 10)
                        .frame(height: geometry.size.height, alignment: .top)
                    }
                }
                .toastable()
            }
            .navigationBarHidden(true)
            .toolbar(showAnyOverlay ? .hidden : .visible, for: .tabBar)
            .overlay {
                if accountViewModel.showDisableTwoFactorConfirm {
                    ConfirmationBottomSheet(
                        title: "Disable 2-factor authentication?",
                        message: "To disable 2FA, please confirm with your authenticator code.",
                        primaryTitle: "Continue",
                        secondaryTitle: "Cancel",
                        isPrimaryDisabled: false,
                        onPrimary: {
                            accountViewModel.showDisableTwoFactorConfirm = false
                            router.push(
                                .accountTwoFactorVerifyCode(
                                    TwoFactorVerificationViewModel(
                                        api: loggedInViewModel.api,
                                        accountViewModel: accountViewModel,
                                        purpose: .disable
                                    )
                                )
                            )
                        },
                        onSecondary: {
                            accountViewModel.showDisableTwoFactorConfirm = false
                        },
                        onTapOutside: {
                            accountViewModel.showDisableTwoFactorConfirm = false
                        }
                    )
                }
                if accountViewModel.showDisableFaceIdConfirm {
                    ConfirmationBottomSheet(
                        title: "Disable Face ID?",
                        message: "Are you sure you want to disable Face ID for this app?",
                        primaryTitle: "Disable",
                        secondaryTitle: "Cancel",
                        isPrimaryDisabled: false,
                        onPrimary: {
                            accountViewModel.confirmDisableFaceId()
                        },
                        onSecondary: {
                            accountViewModel.cancelDisableFaceId()
                        },
                        onTapOutside: {
                            accountViewModel.cancelDisableFaceId()
                        }
                    )
                }
                if accountViewModel.showLogoutConfirm {
                    ConfirmationBottomSheet(
                        title: "Log out",
                        message: "Are you sure you want to log out of your account?",
                        primaryTitle: "Log out",
                        secondaryTitle: "Cancel",
                        isPrimaryDisabled: loggedInViewModel.isLoggingOut,
                        onPrimary: {
                            Task {
                                await loggedInViewModel.logout()
                                accountViewModel.cancelLogoutConfirmation()
                            }
                        },
                        onSecondary: {
                            accountViewModel.cancelLogoutConfirmation()
                        },
                        onTapOutside: {
                            accountViewModel.cancelLogoutConfirmation()
                        }
                    )
                }
            }
        }
}

#Preview {
    AccountView(viewModel: LoggedInViewModel(api: MockApiManager(), windowManager: WindowManager()))
        .environmentObject(Router())
        .environmentObject(ThemeManager())
}
