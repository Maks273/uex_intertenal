//
//  TwoFactorQRCodeView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 04.02.2026.
//

import SwiftUI


struct TwoFactorQRCodeView: View {
    @EnvironmentObject private var router: Router
    @StateObject private var viewModel: TwoFactorSetupViewModel

    init(viewModel: TwoFactorSetupViewModel) {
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
                    UexNavigationView(title: "2-factor Authentication") {
                        router.pop()
                    }

                    PaddedScrollView(verticalPadding: 0, horizontalPadding: 20) {
                        VStack(spacing: 20) {
                            Text("Scan QR Code with Google Authenticator App")
                                .customFont(font: .robotoBold, size: .headline)
                                .foregroundStyle(.primaryText)

                            if let qrText = viewModel.qrText, !qrText.isEmpty {
                                QRCodeView(address: qrText)
                                    .frame(width: 200, height: 200)
                            } else {
                                TwoCircleSpinner(size: 40, lineWidth: 4)
                                    .frame(width: 200, height: 200)
                            }

                            if let secret = viewModel.secret, !secret.isEmpty {
                                Text(secret)
                                    .customFont(font: .robotoRegular, size: .footnote)
                                    .foregroundStyle(.secondaryText)
                                    .multilineTextAlignment(.center)
                                    .padding(.horizontal, 16)
                            }

                            HStack(spacing: 10) {
                                Image(systemName: "exclamationmark.circle.fill")
                                    .foregroundStyle(.primaryGreen)
                                Text("Set up your Google Authenticator app before continuing.\nYou will be unable to verify otherwise.")
                                    .customFont(font: .robotoRegular, size: .footnote)
                                    .foregroundStyle(.primaryText)
                            }
                            .padding(.vertical, 12)
                            .padding(.horizontal, 16)
                            .background(Color.white.opacity(0.08))
                            .clipShape(RoundedRectangle(cornerRadius: 12))

                            HStack(spacing: 12) {
                                SecondaryActionButton(title: "Back", showsBorder: false) {
                                    router.pop()
                                }
                                .frame(height: 44)

                                PrimaryActionButton(title: "Next", systemImageName: "chevron.right") {
                                    router.push(
                                        .accountTwoFactorVerifyCode(
                                            TwoFactorVerificationViewModel(
                                                api: APIManager(),
                                                accountViewModel: viewModel.accountViewModel,
                                                purpose: .enable
                                            )
                                        )
                                    )
                                }
                                .frame(height: 44)
                            }
                            .padding(.top, 8)
                        }
                        .padding(.top, 16)
                    }
                    .frame(height: geometry.size.height, alignment: .top)
                }
            }
        }
        .task {
            await viewModel.loadSecret()
        }
        .navigationBarHidden(true)
    }
}


#Preview("2FA QR Code") {
    let emptyUser = UserResponse(
        id: nil,
        email: nil,
        firstName: nil,
        lastName: nil,
        fullName: nil,
        phone: nil,
        isAddressVerified: false,
        isIdentityVerified: false,
        isSubVerified: false,
        profile: UserProfile(),
        verification: nil,
        picture: nil,
        pictureThumb: nil
    )
    let accountVM = AccountFlowViewModel(user: emptyUser, api: MockApiManager())
    TwoFactorQRCodeView(viewModel: TwoFactorSetupViewModel(api: MockApiManager(), accountViewModel: accountVM))
        .environmentObject(Router())
}
