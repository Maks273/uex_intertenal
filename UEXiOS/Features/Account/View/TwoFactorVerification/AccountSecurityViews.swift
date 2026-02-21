//
//  AccountSecurityViews.swift
//  UEXiOS
//
//  Created by Maks Paidych on 2026-01-30.
//

import SwiftUI

struct TwoFactorSettingsView: View {
    @EnvironmentObject private var router: Router
    @StateObject private var viewModel: TwoFactorSettingsViewModel

    init(viewModel: TwoFactorSettingsViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .top) {
                Image(.background2Ic)
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()

                VStack(spacing: 16) {
                    UexNavigationView(title: "") {
                        router.pop()
                    }
                    .padding(.horizontal, 23)

                    PaddedScrollView(verticalPadding: 0, horizontalPadding: 20) {
                        VStack(alignment: .leading, spacing: 16) {
                            Text("2-FACTOR AUTHENTICATION")
                                .customFont(font: .robotoBold, size: .titleXL)
                                .foregroundStyle(.primaryText)
                                .kerning(1.2)

                            Text("Secure your account with 2-step verification")
                                .customFont(font: .robotoRegular, size: .body)
                                .foregroundStyle(.secondaryText)

                            SelectionFieldView(
                                title: "2-factor Authentication:",
                                value: viewModel.selectedMethod.title,
                                placeholder: "",
                                variant: .large
                            ) {
                                viewModel.isMethodSheetPresented = true
                            }
                            /*
                            Button {
                                viewModel.requireTransactions.toggle()
                            } label: {
                                HStack(spacing: 12) {
                                    Image(viewModel.requireTransactions ? .checkboxSelectedIc : .checkBoxIc)
                                    Text("Require 2FA for transactions")
                                        .customFont(font: .robotoRegular, size: .body)
                                        .foregroundStyle(.primaryText)
                                }
                            }
                            .buttonStyle(.plain)
                             */

                            HStack(spacing: 12) {
                                SecondaryActionButton(title: "Cancel", showsBorder: false) {
                                    router.pop()
                                }
                                .frame(height: 44)

                                PrimaryActionButton(title: "Submit") {
                                    if viewModel.selectedMethod == .googleAuthenticator {
                                        router.push(
                                            .accountTwoFactorQRCode(
                                                TwoFactorSetupViewModel(
                                                    api: viewModel.api,
                                                    accountViewModel: viewModel.accountViewModel
                                                )
                                            )
                                        )
                                    } else {
                                        // When switching to Disabled in settings, ask for code and disable via API.
                                        if viewModel.accountViewModel.user.profile?.is2faEnabled == true {
                                            router.push(
                                                .accountTwoFactorVerifyCode(
                                                    TwoFactorVerificationViewModel(
                                                        api: viewModel.api,
                                                        accountViewModel: viewModel.accountViewModel,
                                                        purpose: .disable
                                                    )
                                                )
                                            )
                                        } else {
                                            router.pop()
                                        }
                                    }
                                }
                                .frame(height: 44)
                            }
                            .padding(.top, 20)
                        }
                        .padding(.top, 16)
                    }
                    .frame(height: geometry.size.height, alignment: .top)
                }
            }
            .overlay {
                if viewModel.isMethodSheetPresented {
                    TwoFactorMethodSheet(selectedMethod: $viewModel.selectedMethod) {
                        viewModel.isMethodSheetPresented = false
                    }
                }
            }
        }
        .navigationBarHidden(true)
    }
}

// MARK: - Preview

private func makePreviewUserFor2FA(twoFa: Bool) -> UserResponse {
    UserResponse(
        id: 1,
        email: "preview@uex.us",
        firstName: "Alex",
        lastName: "Preview",
        fullName: nil,
        phone: nil,
        isAddressVerified: true,
        isIdentityVerified: true,
        isSubVerified: true,
        profile: UserProfile(is2faEnabled: twoFa, isExistAddress: true),
        verification: UserVerification(isAddressVerified: true, isIdentityVerified: true, isSubVerified: true, step: nil),
        picture: nil,
        pictureThumb: nil,
        type: nil,
        applicantId: nil,
        totalVolumes: nil,
        nameMismatchAttempts: nil
    )
}

#Preview("TwoFactorSettingsView") {
    let user = makePreviewUserFor2FA(twoFa: false)
    let accountViewModel = AccountFlowViewModel(user: user, api: MockApiManager())
    let viewModel = TwoFactorSettingsViewModel(api: MockApiManager(), accountViewModel: accountViewModel)
    return TwoFactorSettingsView(viewModel: viewModel)
        .environmentObject(Router())
}
