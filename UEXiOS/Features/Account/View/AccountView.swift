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

    private var accountSetupCompletedCount: Int {
        var n = 0
        if accountViewModel.isKycTier1Passed { n += 1 }
        if accountViewModel.isKycTier2Passed { n += 1 }
        if accountViewModel.user.profile?.is2faEnabled == true { n += 1 }
        return n
    }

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

                                CompleteAccountSetupCardView(
                                    completedCount: accountSetupCompletedCount,
                                    onTap: { accountViewModel.showCompleteAccountSetupSheet = true }
                                )

                                VStack(alignment: .leading, spacing: 12) {
                                    AccountSectionHeaderView(title: "Security")

                                    AccountSettingsRow(title: "Email", value:  accountViewModel.user.email ?? "", hideArrow: true) {
                                        //router.push(.accountChangeEmail(ChangeEmailViewModel(oldEmail: accountViewModel.user.email ?? "")))
                                    }

                                    AccountSettingsRow(title: "Password", value: "••••••••••") {
                                        router.push(.accountChangePassword(ChangePasswordViewModel()))
                                    }

                                    AccountSettingsRow(title: "KYC Verifications", value: nil) {
                                        router.push(.accountKycVerification(KycVerificationViewModel(api: loggedInViewModel.api, userVerification: accountViewModel.user.verification)))
                                    }

//                                    AccountToggleRow(
//                                        title: "2-factor Authentication",
//                                        isOn: Binding(
//                                            get: { accountViewModel.user.profile?.is2faEnabled ?? false },
//                                            set: { newValue in
//                                                if newValue {
//                                                    router.push(
//                                                        .accountTwoFactorSettings(
//                                                            TwoFactorSettingsViewModel(
//                                                                api: loggedInViewModel.api,
//                                                                accountViewModel: accountViewModel
//                                                            )
//                                                        )
//                                                    )
//                                                } else {
//                                                    accountViewModel.showDisableTwoFactorConfirm = true
//                                                }
//                                            }
//                                        )
//                                    )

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
                                    logOutRow
                                }
                                .padding(.bottom, bottomInset)
                                .padding(.top, 10)
                            }
                        }
                        .padding(.top, 10)
                        .frame(height: geometry.size.height, alignment: .top)
                    }

                    if accountViewModel.showCompleteAccountSetupSheet {
                        CompleteAccountSetupSheetView(accountViewModel: accountViewModel, api: loggedInViewModel.api)
                            .environmentObject(router)
                            .transition(.opacity)
                    }
                }
                .toastable()
            }
            .navigationBarHidden(true)
            .animation(.easeInOut(duration: 0.25), value: accountViewModel.showCompleteAccountSetupSheet)
        }

    private var logOutRow: some View {
        HStack(spacing: 10) {
            Text("Log out")
                .customFont(font: .robotoBold, size: .headline)
                .foregroundStyle(.primaryText)
            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 20)
        .background(Color.white.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay {
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.primaryGreenBorder, lineWidth: 1)
        }
        .contentShape(Rectangle())
        .onTapGesture {
            accountViewModel.requestLogoutConfirmation()
        }
    }
}

#Preview {
    AccountView(viewModel: LoggedInViewModel(api: MockApiManager(), windowManager: WindowManager()))
        .environmentObject(Router())
        .environmentObject(ThemeManager())
}
