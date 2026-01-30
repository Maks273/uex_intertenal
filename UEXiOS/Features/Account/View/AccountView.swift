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
            let bottomInset = geometry.safeAreaInsets.bottom + 80
            ZStack(alignment: .top) {
                Image(.background2Ic)
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()

                PaddedScrollView(verticalPadding: 0, horizontalPadding: 20) {
                    VStack(spacing: 16) {
                        AccountHeaderCardView(
                            name: accountViewModel.profile.fullName,
                            accountId: accountViewModel.profile.accountId
                        ) {
                            router.push(.accountInformation(accountViewModel))
                        }

                        HStack(spacing: 10) {
                            AccountStatusPillView(
                                title: accountViewModel.profile.kycTitle,
                                isActive: accountViewModel.profile.isKycVerified
                            )

                            AccountStatusPillView(
                                title: "2FA",
                                isActive: accountViewModel.profile.isTwoFactorEnabled
                            )
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)

                        VStack(alignment: .leading, spacing: 12) {
                            AccountSectionHeaderView(title: "Security")

                            AccountSettingsRow(title: "Email", value: accountViewModel.profile.maskedEmail) {
                                router.push(.accountChangeEmail(ChangeEmailViewModel(oldEmail: accountViewModel.profile.email)))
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
                                    get: { accountViewModel.profile.isTwoFactorEnabled },
                                    set: { newValue in
                                        accountViewModel.requestTwoFactorToggleChange(newValue)
                                        if newValue {
                                            router.push(
                                                .accountTwoFactorSettings(
                                                    TwoFactorSettingsViewModel(
                                                        selectedMethod: .googleAuthenticator,
                                                        requireTransactions: false
                                                    )
                                                )
                                            )
                                        }
                                    }
                                )
                            )
                            AccountToggleRow(
                                title: "Face ID enabled",
                                isOn: Binding(
                                    get: { accountViewModel.profile.isFaceIdEnabled },
                                    set: { accountViewModel.requestFaceIdToggleChange($0) }
                                )
                            )
                        }

                        VStack(alignment: .leading, spacing: 12) {
                            AccountSectionHeaderView(title: "Other settings")

                            AccountSettingsRow(title: "Language", value: accountViewModel.selectedLanguage) {
                                router.push(.accountInformation(accountViewModel))
                            }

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
                        }
                        .padding(.bottom, bottomInset)
                    }
                }
                .frame(height: geometry.size.height, alignment: .top)
            }
        }
        .navigationBarHidden(true)
        .toolbar(showAnyOverlay ? .hidden : .visible, for: .tabBar)
        .overlay {
            if accountViewModel.showDisableTwoFactorConfirm {
                ConfirmationBottomSheet(
                    title: "Disable 2-factor authentication?",
                    message: "You can enable it again at any time from your account settings.",
                    primaryTitle: "Disable",
                    secondaryTitle: "Cancel",
                    isPrimaryDisabled: false,
                    onPrimary: {
                        accountViewModel.confirmDisableTwoFactor()
                    },
                    onSecondary: {
                        accountViewModel.cancelDisableTwoFactor()
                    },
                    onTapOutside: {
                        accountViewModel.cancelDisableTwoFactor()
                    }
                )
            }
        }
        .overlay {
            if accountViewModel.showDisableFaceIdConfirm {
                ConfirmationBottomSheet(
                    title: "Disable Face ID?",
                    message: "You’ll need to enter your password to sign in again.",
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
        }
        .overlay {
            if accountViewModel.showLogoutConfirm {
                ConfirmationBottomSheet(
                    title: "Log out",
                    message: "Are you sure you want to log out of your account?",
                    primaryTitle: "Log out",
                    secondaryTitle: "Cancel",
                    isPrimaryDisabled: false,
                    onPrimary: {
                        accountViewModel.cancelLogoutConfirmation()
                        Task {
                            await loggedInViewModel.logout()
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
