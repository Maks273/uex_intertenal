//
//  BuyCryptoView.swift
//  UEXiOS
//

import SwiftUI

struct BuyCryptoView: View {
    @EnvironmentObject private var router: Router
    @ObservedObject var viewModel: BuyCryptoViewModel

    private static let youPayRowHeight: CGFloat = 60
    private static let currencySelectorWidth: CGFloat = 110

    var body: some View {
        VStack(alignment: .center, spacing: 15) {
            UexNavigationView(title: "Buy Crypto") {
                router.pop()
            }
            .padding(.horizontal, 23)

            PaddedScrollView(isFixedHeight: true, verticalPadding: 0, horizontalPadding: 20) {
                VStack(alignment: .leading, spacing: 18) {
                    youPaySection
                    youReceiveSection
                    rateSection
                    paymentMethodField
                    transactionSummarySection
                    reviewOrderButton
                    Spacer(minLength: 20)
                }
            }
        }
        .sheet(isPresented: $viewModel.showPaymentMethodSheet) {
            BuyCryptoChoosePaymentMethodSheetView(viewModel: viewModel)
        }
        .background(
            Image(.background2Ic)
                .resizable()
                .ignoresSafeArea()
                .scaledToFill()
        )
        .navigationBarHidden(true)
    }

    private var youPaySection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("You pay")
                .customFont(font: .robotoBold, size: .body)
                .foregroundStyle(.primaryText)
                .padding(.leading, 20)

            HStack(alignment: .center, spacing: 5) {
                AmountInputFieldView(
                    amountText: $viewModel.payAmount,
                    title: nil,
                    currencyCode: nil,
                    fieldHeight: Self.youPayRowHeight,
                    onMax: { viewModel.tapMax() }
                )
                .frame(maxWidth: .infinity)

                SelectionFieldView(
                    title: nil,
                    value: viewModel.payCurrency,
                    placeholder: "USD",
                    variant: .large,
                    fieldHeight: Self.youPayRowHeight,
                    valuePaddingHorizontal: 20,
                    onTap: {
                        // Currency picker (UI-only: keep USD)
                    }
                )
                .frame(width: Self.currencySelectorWidth)
            }
        }
    }

    private var youReceiveSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("You receive")
                .customFont(font: .robotoBold, size: .body)
                .foregroundStyle(.primaryText)
                .padding(.leading, 20)

            HStack(alignment: .center, spacing: 5) {
                Text(viewModel.youReceiveSummaryText)
                    .customFont(font: .robotoBold, size: .headline)
                    .foregroundStyle(.primaryText)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.leading, 20)
                    .padding(.trailing, 15)
                    .frame(height: Self.youPayRowHeight, alignment: .center)
                    .background(Color.white.opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: 15))

                SelectionFieldView(
                    title: nil,
                    value: viewModel.receiveCryptoCode,
                    placeholder: "0",
                    variant: .large,
                    fieldHeight: Self.youPayRowHeight,
                    valuePaddingHorizontal: 20,
                    onTap: {
                        // Crypto picker (UI-only: keep USDT)
                    }
                )
                .frame(width: Self.currencySelectorWidth)
            }
        }
        .padding(.top, 22)
    }

    private var rateSection: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(viewModel.rateText)
                .customFont(font: .robotoRegular, size: .body)
                .foregroundStyle(.primaryText)
            Text(viewModel.rateUpdatedText)
                .customFont(font: .robotoRegular, size: .footnote)
                .foregroundStyle(.tertiaryText)
        }
        .padding(.horizontal, 10)
        .padding(.top, -13)
    }

    private var paymentMethodField: some View {
        SelectionFieldView(
            title: "Choose payment method",
            value: viewModel.selectedPaymentMethodTitle,
            placeholder: "Payment method",
            variant: .large
        ) {
            viewModel.openPaymentMethodSheet()
        }
        .padding(.top, 5)
    }

    private var transactionSummarySection: some View {
        KeyValueListView(
            padding: 15,
            cornerRadius: 12,
            backgroundColor: Color.white.opacity(0.08),
            borderColor: .primaryGreenBorder,
            borderWidth: 1
        ) {
            KeyValueRowView(title: "You pay",
                            value: viewModel.youPaySummaryText,
                            fontSize: .body,
                            showsDivider: true)

            FeeDetailsSectionView(
                exchangeRateText: nil,
                feeOptions: buyCryptoFeeOptions,
                totalFeeText: viewModel.totalFeeText,
                isFeeOptionsEnabled: true
            )

            if viewModel.showFeeInfoBanner {
                FeeBannerView(
                    text: "Pay fees in UEXC and save on exchange costs.",
                    imageURL: nil,
                    currencyCode: "UEXC",
                    showsClose: true,
                    showsBuyButton: false,
                    onClose: { viewModel.dismissFeeInfoBanner() }
                )
                .padding(.vertical, 8)
                .padding(.horizontal, -8)
            }

            KeyValueRowView(
                title: "Total",
                value: viewModel.totalChargedText,
                titleFont: .robotoBold,
                valueFont: .robotoBold,
                fontSize: .body,
                titleColor: .primaryLightBlue,
                valueColor: .primaryLightBlue,
                showsDivider: false,
                isHighlighted: true
            )
            .padding(.horizontal, -8)
        }
        .padding(.horizontal, -8)
    }

    private var buyCryptoFeeOptions: [FeeOptionItem] {
        BuyCryptoFeePaymentOption.allCases.map { option in
            FeeOptionItem(
                id: option.rawValue,
                title: option.rawValue,
                isSelected: viewModel.feePaymentOption == option,
                onSelect: { viewModel.toggleFeePayment(to: option) }
            )
        }
    }

    private var reviewOrderButton: some View {
        PrimaryActionButton(title: "Review order", systemImageName: "chevron.right") {
            viewModel.reviewOrder()
            router.push(.buyCryptoConfirm(viewModel))
        }
    }
}

// MARK: - Preview

#Preview("Buy Crypto") {
    BuyCryptoView(viewModel: BuyCryptoViewModel())
        .environmentObject(Router())
}
