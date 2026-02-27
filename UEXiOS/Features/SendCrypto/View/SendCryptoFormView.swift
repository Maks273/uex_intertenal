//
//  SendCryptoFormView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 22.01.2026.
//

import SwiftUI

struct SendCryptoFormView: View {
    @EnvironmentObject private var router: Router
    @StateObject private var viewModel: SendCryptoViewModel
    @State private var showUexcBanner = true

    init(viewModel: SendCryptoViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }
    
    var body: some View {
        VStack(alignment: .center, spacing: 16) {
            UexNavigationView(title: "Send Crypto") {
                router.pop()
            }
            .padding(.horizontal, 23)
            
            PaddedScrollView(verticalPadding: 0, horizontalPadding: 23) {
                VStack(alignment: .leading, spacing: 20) {
                    warningBanner
                    
                    recipientField

                    if viewModel.hasDestinationTag {
                        destinationTagField
                    }

                    amountField

                    summarySection

                    Button {
                        Task {
                            let success = await viewModel.loadCheckLimit()
                            if success {
                                router.push(.sendCryptoConfirm(viewModel))
                            }
                        }
                    } label: {
                        HStack(alignment: .center, spacing: 10) {
                            Text("Review order")
                                .customFont(font: .robotoBold, size: .headline)
                                                        
                            Image(.arrowForwardIc)
                                .renderingMode(.template)
                                .foregroundStyle(.primaryButtonText)
                        }
                        .padding(.horizontal, 18)
                        .buttonStyle(.primary, isDisabled: !viewModel.isReviewEnabled)
                    }
                    .disabled(!viewModel.isReviewEnabled || viewModel.isCheckingLimit)
                    .opacity(viewModel.isReviewEnabled && !viewModel.isCheckingLimit ? 1 : 0.6)
                }
                .padding(.top, 6)
            }
        }
        .toastable()
        .background(
            Image(.background2Ic)
                .resizable()
                .ignoresSafeArea()
                .scaledToFill()
        )
        .navigationBarBackButtonHidden()
        .task {
            await viewModel.loadAvailableBalance()
            await viewModel.loadCheckLimitForLimitsOnly()
            if viewModel.isReviewEnabled {
                _ = await viewModel.loadCheckLimit()
            }
        }
        .onChange(of: viewModel.amountText) { _, _ in viewModel.invalidateCheckLimit() }
        .onChange(of: viewModel.recipientText) { _, _ in viewModel.invalidateCheckLimit() }
        .onChange(of: viewModel.destinationTagText) { _, _ in viewModel.invalidateCheckLimit() }
        .task(id: viewModel.checkLimitInputId) {
            try? await Task.sleep(nanoseconds: 500_000_000)
            if viewModel.isReviewEnabled {
                _ = await viewModel.loadCheckLimit()
            } else if !viewModel.recipientText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                await viewModel.loadCheckLimitForLimitsOnly()
            }
        }
    }

    private var warningBanner: some View {
        WarningBannerView(
            text: "Only send \(viewModel.selectedCurrencyCode) on \(viewModel.selectedNetworkDisplayName) network to this address, receiving any other coin will result in permanent loss.",
            style: .regular
        )
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    private var recipientField: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Enter the wallet address or email of the user UEX US")
                .customFont(font: .robotoBold, size: .body)
                .foregroundStyle(.primaryText)
                .padding(.horizontal, 10)
            
            FormFieldView(
                text: $viewModel.recipientText,
                placeholder: "Recipient Wallet or Email",
                keyboardType: .asciiCapable,
                textInputAutocapitalization: .never,
                autocorrectionDisabled: true,
                inputTransform: { raw in
                    let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
                    let noWhitespace = String(trimmed.filter { !$0.isWhitespace })
                    return noWhitespace
                }
            ) {
                Button {
                    router.push(.sendCryptoSelectAddress(viewModel))
                } label: {
                    Image(.bookIc)
                        .frame(width: 30, height: 30)
                        .background(Color.primaryBlue.opacity(0.1))
                        .clipShape(Circle())
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var destinationTagField: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Destination tag (memo)")
                .customFont(font: .robotoBold, size: .body)
                .foregroundStyle(.primaryText)

            FormFieldView(
                text: $viewModel.destinationTagText,
                placeholder: "Enter destination tag",
                keyboardType: .asciiCapable,
                textInputAutocapitalization: .never,
                autocorrectionDisabled: true
            )
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var amountField: some View {
        VStack(alignment: .leading, spacing: 8) {
            AmountInputFieldView(
                amountText: $viewModel.amountText,
                currencyCode: viewModel.selectedCurrencyCode
            ) {
                viewModel.setMaxAmount()
            }
            if viewModel.minLimitText != nil || viewModel.maxLimitText != nil {
                minMaxLimitRow
            }
        }
    }

    private var minMaxLimitRow: some View {
        HStack(spacing: 4) {
            if let minText = viewModel.minLimitText {
                Text("Min \(minText)")
                    .customFont(font: .robotoRegular, size: .footnote)
                    .foregroundStyle(.secondaryText)
            }
            if viewModel.minLimitText != nil && viewModel.maxLimitText != nil {
                Text("•")
                    .customFont(font: .robotoRegular, size: .footnote)
                    .foregroundStyle(.secondaryText)
            }
            if let maxText = viewModel.maxLimitText {
                Text("Max \(maxText)")
                    .customFont(font: .robotoRegular, size: .footnote)
                    .foregroundStyle(.secondaryText)
            }
        }
        .padding(.horizontal, 10)
    }
    
    private var summarySection: some View {
        KeyValueListView(backgroundColor: .clear) {
            KeyValueRowView(title: "Account \(viewModel.accountNameText)", value: viewModel.availableBalanceText)
            KeyValueRowView(title: "Network", value: viewModel.selectedNetworkDisplayName)

            FeeDetailsSectionView(
                exchangeRateText: nil,
                feeOptions: viewModel.feeOptions,
                totalFeeText: viewModel.totalFeeText,
                isFeeOptionsEnabled: viewModel.isFeeOptionsEnabled,
                feeBannerState: viewModel.feeBannerState,
                showUexcBanner: $showUexcBanner,
                uexcImageURL: viewModel.uexcLogoUrl,
                uexcCurrencyCode: "UEXC",
                onBuyUexc: {
                    let buyVm = BuyCryptoViewModel()
                    buyVm.api = viewModel.api
                    router.push(.buyCrypto(buyVm))
                }
            )

            KeyValueRowView(
                title: "Total",
                value: viewModel.totalAmountText,
                titleColor: .primaryLightBlue,
                valueColor: .primaryLightBlue,
                showsDivider: false,
                isHighlighted: true
            )
            .padding(.horizontal, -10)
            .padding(.top, 5)
        }
    }

}

#Preview {
    let currency = BalanceCurrency(
        id: 24,
        name: "Tether",
        code: "USDT",
        symbol: "USDT",
        decimal: 6,
        logo: "usdt.png",
        type: "crypto",
        isBase: true,
        network: "TRX",
        chainIcon: nil,
        chainTitle: "Tron",
        chainShortName: "TRX",
        hasDestinationTag: false
    )
    let balance = Balance(
        id: 24,
        balance: "9.22337203",
        balanceUsd: "9.22",
        sort: 1,
        currency: currency,
        address: nil,
        hash: nil
    )
    let checkLimit = CheckCryptoWithdrawalLimitData(
        amount: "120",
        grossAmount: "121.5",
        totalFee: "1.5 USDT",
        feeOtherCurrency: [
            CryptoWithdrawalFeeCurrency(id: 26, code: "UEXC", amount: "8"),
            CryptoWithdrawalFeeCurrency(id: 24, code: "USDT", amount: "1.5")
        ]
    )
    let viewModel = SendCryptoViewModel(
        api: MockApiManager(),
        preselectedBalance: balance,
        previewCheckLimit: checkLimit,
        previewAvailableBalance: Decimal(string: "9.22337203")
    )
    viewModel.amountText = "120"
    viewModel.recipientText = "test+5@gmail.com"
    return SendCryptoFormView(viewModel: viewModel)
        .environmentObject(Router())
}

