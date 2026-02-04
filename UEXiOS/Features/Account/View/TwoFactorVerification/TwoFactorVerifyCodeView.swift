//
//  TwoFactorVerifyCodeView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 04.02.2026.
//

import SwiftUI


struct TwoFactorVerifyCodeView: View {
    @EnvironmentObject private var router: Router
    @StateObject private var viewModel: TwoFactorVerificationViewModel
    private let boxAmount = 6

    init(viewModel: TwoFactorVerificationViewModel) {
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
                        VStack(alignment: .leading, spacing: 20) {
                            Text("2-FACTOR AUTHENTICATION")
                                .customFont(font: .robotoBold, size: .titleXL)
                                .foregroundStyle(.primaryText)
                                .kerning(1.2)

                            VStack(alignment: .leading, spacing: 6) {
                                Text("Use the code from the")
                                    .customFont(font: .robotoBold, size: .body)
                                    .foregroundStyle(.primaryText)

                                HStack(spacing: 8) {
                                    Image(.googleAuthIc)
                                    Text("Google Authenticator app:")
                                        .customFont(font: .robotoBold, size: .body)
                                        .foregroundStyle(.primaryText)
                                }
                            }

                            HStack(spacing: 12) {
                                ForEach(0..<boxAmount, id: \.self) { index in
                                    VerficationTextField(
                                        text: $viewModel.codes[index],
                                        isFirstResponder: viewModel.isFirstResponders[index],
                                        onChanged: { _ in
                                            viewModel.changeFirstResponder(index + 1)
                                        },
                                        onDelete: {
                                            viewModel.changeFirstResponder(index - 1)
                                        }
                                    )
                                    .frame(
                                        width: max(0, CGFloat(geometry.size.width / CGFloat(boxAmount)) - 19),
                                        height: max(0, CGFloat(geometry.size.width / CGFloat(boxAmount)) - 19)
                                    )
                                }
                            }

                            Button {
                                viewModel.rememberDevice.toggle()
                            } label: {
                                HStack(spacing: 10) {
                                    Image(viewModel.rememberDevice ? .checkboxSelectedIc : .checkBoxIc)
                                    Text("Remember me in this browser for 1 week")
                                        .customFont(font: .robotoRegular, size: .footnote)
                                        .foregroundStyle(.primaryText)
                                }
                            }
                            .buttonStyle(.plain)

                            HStack(spacing: 12) {
                                SecondaryActionButton(title: "Back", showsBorder: false) {
                                    router.pop()
                                }
                                .frame(height: 44)

                                PrimaryActionButton(title: "Verify", isDisabled: viewModel.code.count != boxAmount) {
                                    Task {
                                        let ok = await viewModel.submit()
                                        if ok {
                                            router.pop(count: 2)
                                        }
                                    }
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
        .navigationBarHidden(true)
    }
}


#Preview("2FA Verify Code") {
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
    TwoFactorVerifyCodeView(viewModel: TwoFactorVerificationViewModel(api: MockApiManager(), accountViewModel: accountVM, purpose: .enable))
        .environmentObject(Router())
}
