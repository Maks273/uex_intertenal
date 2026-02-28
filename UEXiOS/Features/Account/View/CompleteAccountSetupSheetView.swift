//
//  CompleteAccountSetupSheetView.swift
//  UEXiOS
//
//

import SwiftUI

private enum Layout {
    static let screenPaddingH: CGFloat = 20
    static let headerPaddingTop: CGFloat = 20
    static let headerPaddingBottom: CGFloat = 16
    static let sectionSpacing: CGFloat = 10
    static let rowsSpacing: CGFloat = 0
    static let rowPadding: CGFloat = 16
    static let listCornerRadius: CGFloat = 16
    static let panelCornerRadius: CGFloat = 23
    static let titleTagSpacing: CGFloat = 8
    static let titleSubtitleSpacing: CGFloat = 5
    static let completionSpacing: CGFloat = 5
    static let completionCheckmarkSize: CGFloat = 80
    static let completionCheckmarkTop: CGFloat = 40
    static let doneButtonBottom: CGFloat = 32
    static let progressPillWidth: CGFloat = 120
    static let progressPillHeight: CGFloat = 27
    static let progressPillCornerRadius: CGFloat = 5
}

struct CompleteAccountSetupSheetView: View {
    @EnvironmentObject private var router: Router
    @ObservedObject var accountViewModel: AccountFlowViewModel
    let api: APIManagerProtocol

    private func close() {
        accountViewModel.showCompleteAccountSetupSheet = false
    }

    private var completedCount: Int {
        var n = 0
        if accountViewModel.isKycTier1Passed { n += 1 }
        if accountViewModel.isKycTier2Passed { n += 1 }
        if accountViewModel.user.profile?.is2faEnabled == true { n += 1 }
        return n
    }

    private var subtitle: String {
        switch completedCount {
        case 3: return "Your account is fully secured."
        case 2: return "One step left to secure your account"
        default: return "Secure your account and unlock withdrawals"
        }
    }

    private static var panelHeight: CGFloat {
        UIScreen.main.bounds.height * 0.45
    }

    //MARK: body
    var body: some View {
        ZStack(alignment: .bottom) {
            VisualEffectView(effect: UIBlurEffect(style: .systemUltraThinMaterialDark))
                .ignoresSafeArea()
                .contentShape(Rectangle())
                .onTapGesture { close() }

            VStack(spacing: 0) {
                Spacer(minLength: 0)
                header
                if completedCount == 3 {
                    completionContent
                        .padding(.top, -20)
                } else {
                    stepsContent
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: Self.panelHeight)
            .background(Color.primaryBackground.ignoresSafeArea(edges: .bottom))
            .clipShape(RoundedCorner(radius: Layout.panelCornerRadius, corners: [.topLeft, .topRight]))
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
            .ignoresSafeArea(edges: .bottom)
        }
        .ignoresSafeArea(.keyboard, edges: .bottom)
    }

    
    //MARK: header
    private var header: some View {
        HStack {
            Text(completedCount == 3 ? "Account Setup Complete" : "Complete Account Setup")
                .customFont(font: .robotoBold, size: .title2)
                .foregroundStyle(.primaryText)

            Spacer()

            Button {
                close()
            } label: {
                Image(.closeIc)
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFill()
                    .foregroundStyle(.primaryGrayIcons)
                    .frame(width: 16, height: 16)
                    .padding(12.5)
                    .background(Color.white.opacity(0.1))
                    .clipShape(Circle())
            }
        }
        .padding(.horizontal, Layout.screenPaddingH)
        .padding(.top, Layout.headerPaddingTop)
        .padding(.bottom, Layout.headerPaddingBottom)
    }

    
    //MARK: stepsContent
    private var stepsContent: some View {
        VStack(alignment: .leading, spacing: Layout.sectionSpacing) {
            VStack(alignment: .leading, spacing: 5) {
                Text("\(completedCount) of 3 completed")
                    .customFont(font: .robotoRegular, size: .body)
                    .foregroundStyle(.primary)
                    .frame(width: Layout.progressPillWidth, height: Layout.progressPillHeight, alignment: .center)
                    .background(Color.white.opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: Layout.progressPillCornerRadius))
                
                Text(subtitle)
                    .customFont(font: .robotoRegular, size: .body)
                    .foregroundStyle(.primaryText)
                    .multilineTextAlignment(.leading)
            }
            .padding(.leading, 20)
            
            
            
            VStack(spacing: 0) {
                setupRow(
                    title: "Identity Verification",
                    tag: accountViewModel.isKycTier1Passed ? nil : "Required",
                    subtitle1: "KYC Tier 1 •",
                    subtitle2: accountViewModel.isKycTier1Passed ? "Verified" : "Not verified",
                    isCompleted: accountViewModel.isKycTier1Passed,
                    onTap: {
                        close()
                        if accountViewModel.user.profile?.isExistAddress == false {
                            router.push(.accountKycAddressForm(accountViewModel))
                        } else if accountViewModel.isKycTier1Passed {
                            router.push(.accountKycVerification(KycVerificationViewModel(api: api, userVerification: accountViewModel.user.verification, selectedTab: .address)))
                        } else {
                            router.push(.accountKycVerification(KycVerificationViewModel(api: api, userVerification: accountViewModel.user.verification)))
                        }
                    }
                )
                .background(accountViewModel.isKycTier1Passed ? .clear : Color.white.opacity(0.08))
                
                listDivider
                setupRow(
                    title: "Enhanced Verification",
                    tag: accountViewModel.isKycTier2Passed ? nil : "Optional",
                    subtitle1: "KYC Tier 2 •",
                    subtitle2: accountViewModel.isKycTier2Passed ? "Verified" : "Not verified",
                    isCompleted: accountViewModel.isKycTier2Passed,
                    onTap: {
                        close()
                        if accountViewModel.user.profile?.isExistAddress == false {
                            router.push(.accountKycAddressForm(accountViewModel))
                        } else {
                            router.push(.accountKycVerification(KycVerificationViewModel(api: api, userVerification: accountViewModel.user.verification, selectedTab: .tier2)))
                        }
                    }
                )
                .background(accountViewModel.isKycTier2Passed ? .clear : Color.white.opacity(0.08))
                listDivider
                setupRow(
                    title: accountViewModel.user.profile?.is2faEnabled == true ? "2-Factor Authentication" : "Enable 2-Factor Authentication",
                    tag: accountViewModel.user.profile?.is2faEnabled == true ? nil : "Recommended",
                    subtitle1: accountViewModel.user.profile?.is2faEnabled == true ? "Enabled" : nil, subtitle2: "",
                    isCompleted: accountViewModel.user.profile?.is2faEnabled == true,
                    onTap: {
                        close()
                        router.push(.accountTwoFactorSettings(TwoFactorSettingsViewModel(api: api, accountViewModel: accountViewModel)))
                    }
                )
                .background(accountViewModel.user.profile?.is2faEnabled == true ? .clear : Color.white.opacity(0.08))
            }
            .padding(.top, 8)

            Spacer(minLength: 0)
        }
    }

    //MARK: completionContent
    private var completionContent: some View {
        VStack(spacing: 20) {
            VStack(spacing: 5) {
                Image(.verifiedIc)
                    .resizable()
                    .frame(width: 55, height: 55)
                    .padding(.top, Layout.completionCheckmarkTop)
                
                Text("3 of 3 completed")
                    .customFont(font: .robotoRegular, size: .subheadline)
                    .foregroundStyle(.secondaryText)
                    .padding(.top, 8)
                
                Text(subtitle)
                    .customFont(font: .robotoRegular, size: .body)
                    .foregroundStyle(.primaryText)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
                
            }

            PrimaryActionButton(title: "Done", verticalPaddingsForText: 2) {
                UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                close()
            }
            .padding(.horizontal, Layout.screenPaddingH)
            
            Spacer()
        }
    }

    //MARK: listDivider
    private var listDivider: some View {
        Rectangle()
            .fill(Color.white.opacity(0.1))
            .frame(height: 1)
    }

    //MARK: setupRow
    private func setupRow(
        title: String,
        tag: String?,
        subtitle1: String?,
        subtitle2: String?,
        isCompleted: Bool,
        onTap: @escaping () -> Void
    ) -> some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: Layout.titleSubtitleSpacing) {
                    HStack(spacing: Layout.titleTagSpacing) {
                        Text(title)
                            .customFont(font: .robotoRegular, size: .body)
                            .foregroundStyle(.primaryText)
                        if let tag {
                            Text(tag)
                                .customFont(font: .robotoBold, size: .footnote)
                                .foregroundStyle(.primaryText)
                                .lineLimit(1)
                                .minimumScaleFactor(0.8)
                                .padding(.vertical, 3)
                                .padding(.horizontal, 6)
                                .background(.primaryGreen.opacity(0.3))
                                .clipShape(RoundedRectangle(cornerRadius: 5))
                                .overlay {
                                    RoundedRectangle(cornerRadius: 5)
                                        .stroke(Color.white.opacity(0.1), lineWidth: 1)
                                }
                        }
                    }
                    if let subtitle1, let subtitle2 {
                        HStack(spacing: 5) {
                            Text(subtitle1)
                                .customFont(font: .robotoRegular, size: .footnote)
                                .foregroundStyle(.secondaryText)
                            
                            Text(subtitle2)
                                .customFont(font: .robotoBold, size: .footnote)
                                .foregroundStyle(.primaryText)
                        }
                    }
                }
                Spacer(minLength: 0)
                if isCompleted {
                    Image(.verifiedIc)
                    .resizable()
                    .frame(width: 20, height: 20)
                } else {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(.primaryText.opacity(0.7))
                }
            }
            .padding(.horizontal, Layout.screenPaddingH)
            .padding(.vertical, Layout.rowPadding)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Previews

private func makePreviewUser(tier1: Bool, tier2: Bool, twoFa: Bool) -> UserResponse {
    UserResponse(
        id: 1,
        email: "preview@uex.us",
        firstName: "Alex",
        lastName: "Preview",
        fullName: nil,
        phone: nil,
        isAddressVerified: tier1,
        isIdentityVerified: tier1,
        isSubVerified: tier2,
        profile: UserProfile(
            is2faEnabled: twoFa,
            isExistAddress: true
        ),
        verification: UserVerification(
            isAddressVerified: tier1,
            isIdentityVerified: tier1,
            isSubVerified: tier2
        ),
        picture: nil,
        pictureThumb: nil,
        type: nil,
        applicantId: nil,
        totalVolumes: nil,
        nameMismatchAttempts: nil
    )
}

#Preview("CompleteAccountSetupSheetView - 0 of 3") {
    let user = makePreviewUser(tier1: false, tier2: false, twoFa: false)
    return CompleteAccountSetupSheetView(
        accountViewModel: AccountFlowViewModel(user: user, api: MockApiManager()),
        api: MockApiManager()
    )
    .environmentObject(Router())
}

#Preview("CompleteAccountSetupSheetView - 1 of 3") {
    let user = makePreviewUser(tier1: true, tier2: false, twoFa: false)
    return CompleteAccountSetupSheetView(
        accountViewModel: AccountFlowViewModel(user: user, api: MockApiManager()),
        api: MockApiManager()
    )
    .environmentObject(Router())
}

#Preview("CompleteAccountSetupSheetView - Complete") {
    let user = makePreviewUser(tier1: true, tier2: true, twoFa: true)
    return CompleteAccountSetupSheetView(
        accountViewModel: AccountFlowViewModel(user: user, api: MockApiManager()),
        api: MockApiManager()
    )
    .environmentObject(Router())
}



