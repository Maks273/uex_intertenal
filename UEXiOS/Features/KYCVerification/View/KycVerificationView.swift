//
//  KycVerificationView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 2026-01-30.
//

import SwiftUI

struct KycVerificationView: View {
    @EnvironmentObject private var router: Router
    @StateObject private var viewModel: KycVerificationViewModel

    init(viewModel: KycVerificationViewModel = KycVerificationViewModel()) {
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

                    PaddedScrollView(verticalPadding: 0, horizontalPadding: 20) {
                        VStack(alignment: .leading, spacing: 16) {
                            Text("KYC VERIFICATIONS")
                                .customFont(font: .robotoBold, size: .titleXL)
                                .foregroundStyle(.primaryText)
                                .kerning(1.2)

                            Text("Verification is required to confirm your identity, ensure account security, and gain access to all features of the service")
                                .customFont(font: .robotoRegular, size: .body)
                                .foregroundStyle(.primaryText)

                            CustomHorizontalSelector(
                                options: KycTab.allCases,
                                selectedOption: viewModel.selectedTab,
                                baseLineHorizontalInset: -25,
                                title: { $0.title }
                            ) { option in
                                viewModel.selectedTab = option
                            }

                            switch viewModel.selectedTab {
                            case .identity:
                                IdentityVerificationSection(viewModel: viewModel)
                            case .address:
                                AddressVerificationSection(viewModel: viewModel)
                            case .tier2:
                                KycTierPlaceholderView()
                            }
                        }
                        .padding(.top, 8)
                    }
                    .frame(height: geometry.size.height, alignment: .top)
                }
                .frame(height: geometry.size.height, alignment: .top)
            }
        }
        .navigationBarHidden(true)
    }
}


#Preview("KYC Identity Form") {
    KycVerificationView(viewModel: KycVerificationViewModel())
        .environmentObject(Router())
}

#Preview("KYC Identity Pending") {
    KycVerificationView(viewModel: .mockIdentityPending())
        .environmentObject(Router())
}

#Preview("KYC Identity Verified") {
    KycVerificationView(viewModel: .mockIdentityVerified())
        .environmentObject(Router())
}

#Preview("KYC Identity Rejected") {
    KycVerificationView(viewModel: .mockIdentityRejected())
        .environmentObject(Router())
}

#Preview("KYC Address Pending") {
    KycVerificationView(viewModel: .mockAddressPending())
        .environmentObject(Router())
}

#Preview("KYC Address Verified") {
    KycVerificationView(viewModel: .mockAddressVerified())
        .environmentObject(Router())
}

#Preview("KYC Address Rejected") {
    KycVerificationView(viewModel: .mockAddressRejected())
        .environmentObject(Router())
}
