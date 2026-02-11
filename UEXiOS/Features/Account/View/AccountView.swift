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


                                VStack(spacing: 10) {
                                    
                                    AccountStatusPillView(
                                        title: accountViewModel.isKycTier1Passed ? "KYC Tier 1 Passed" : "KYC Tier 1 Not Passed",
                                        isActive: accountViewModel.isKycTier1Passed,
                                        onTap: {
                                            if accountViewModel.user.profile?.isExistAddress == false {
                                                router.push(.accountKycAddressForm(accountViewModel))
                                            } else {
                                                router.push(.accountKycVerification(KycVerificationViewModel(api: loggedInViewModel.api)))
                                            }
                                        }
                                    )
                                    AccountStatusPillView(
                                        title: accountViewModel.isKycTier2Passed ? "KYC Tier 2 Passed" : "KYC Tier 2 Not Passed",
                                        isActive: accountViewModel.isKycTier2Passed,
                                        onTap: {
                                            if accountViewModel.user.profile?.isExistAddress == false {
                                                router.push(.accountKycAddressForm(accountViewModel))
                                            } else {
                                                router.push(.accountKycVerification(KycVerificationViewModel(api: loggedInViewModel.api, selectedTab: .tier2)))
                                            }
                                        }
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
                                        router.push(.accountKycVerification(KycVerificationViewModel(api: loggedInViewModel.api)))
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
                                            get: { accountViewModel.isFaceIdEnabled || accountViewModel.isFaceIdEnabling },
                                            set: { accountViewModel.requestFaceIdToggleChange($0) }
                                        ),
                                        disabled: accountViewModel.isFaceIdEnabling
                                    )
                                }

                                VStack(alignment: .leading, spacing: 12) {
                                    //AccountSectionHeaderView(title: "Other settings")
                                    /*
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
                                    */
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
        }
}

#Preview {
    AccountView(viewModel: LoggedInViewModel(api: MockApiManager(), windowManager: WindowManager()))
        .environmentObject(Router())
        .environmentObject(ThemeManager())
}
