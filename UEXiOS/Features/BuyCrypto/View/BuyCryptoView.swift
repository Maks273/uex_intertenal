//
//  BuyCryptoView.swift
//  UEXiOS
//

import SwiftUI

struct BuyCryptoView: View {
    @EnvironmentObject private var router: Router
    @ObservedObject var viewModel: BuyCryptoViewModel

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
                .customFont(font: .robotoRegular, size: .headline)
                .foregroundStyle(.secondaryText)

            HStack(spacing: 10) {
                TextField("0", text: $viewModel.payAmount)
                    .keyboardType(.decimalPad)
                    .customFont(font: .robotoBold, size: .title3)
                    .foregroundStyle(.primaryText)
                    .padding(.vertical, 14)
                    .padding(.leading, 20)
                    .background(Color.white.opacity(0.08))
                    .clipShape(RoundedRectangle(cornerRadius: 12))

                Button("Max") {
                    viewModel.tapMax()
                }
                .customFont(font: .robotoBold, size: .body)
                .foregroundStyle(.primaryBlue)
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .background(Color.white.opacity(0.08))
                .clipShape(RoundedRectangle(cornerRadius: 12))

                Button {
                    // Currency picker (UI-only: keep USD)
                } label: {
                    HStack(spacing: 4) {
                        Text(viewModel.payCurrency)
                            .customFont(font: .robotoBold, size: .body)
                            .foregroundStyle(.primaryText)
                        Image(.dropdownDownArrowIc)
                            .renderingMode(.template)
                            .foregroundStyle(.primaryText)
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 14)
                    .background(Color.white.opacity(0.08))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
            }

            Text(viewModel.minMaxHintText)
                .customFont(font: .robotoRegular, size: .caption1)
                .foregroundStyle(.tertiaryText)
        }
    }

    private var youReceiveSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("You receive")
                .customFont(font: .robotoRegular, size: .headline)
                .foregroundStyle(.secondaryText)

            HStack(spacing: 10) {
                Text("\(viewModel.receiveAmount) \(viewModel.receiveCryptoCode)")
                    .customFont(font: .robotoBold, size: .title3)
                    .foregroundStyle(.primaryText)
                    .padding(.vertical, 14)
                    .padding(.leading, 20)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.white.opacity(0.08))
                    .clipShape(RoundedRectangle(cornerRadius: 12))

                Button {
                    // Crypto picker (UI-only: keep USDT)
                } label: {
                    HStack(spacing: 4) {
                        Text(viewModel.receiveCryptoCode)
                            .customFont(font: .robotoBold, size: .body)
                            .foregroundStyle(.primaryText)
                        Image(.dropdownDownArrowIc)
                            .renderingMode(.template)
                            .foregroundStyle(.primaryText)
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 14)
                    .background(Color.white.opacity(0.08))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
            }
        }
    }

    private var rateSection: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(viewModel.rateText)
                .customFont(font: .robotoRegular, size: .body)
                .foregroundStyle(.primaryText)
            Text(viewModel.rateUpdatedText)
                .customFont(font: .robotoRegular, size: .caption1)
                .foregroundStyle(.tertiaryText)
        }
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
    }

    private var transactionSummarySection: some View {
        VStack(alignment: .leading, spacing: 0) {
            KeyValueRowView(title: "You pay", value: viewModel.youPaySummaryText, showsDivider: true)
            HStack(spacing: 16) {
                Text("Fee payment")
                    .customFont(font: .robotoBold, size: .headline)
                    .foregroundStyle(.primaryText)
                Spacer()
                CustomHorizontalSelector(
                    options: BuyCryptoFeePaymentOption.allCases,
                    selectedOption: viewModel.feePaymentOption,
                    disableScroll: true,
                    title: { $0.rawValue },
                    onSelect: { viewModel.toggleFeePayment(to: $0) }
                )
            }
            .padding(.vertical, 12)

            KeyValueRowView(title: "Total Fee", value: viewModel.totalFeeText, showsDivider: true)
            if viewModel.showFeeInfoBanner {
                feeInfoBanner
            }
            KeyValueRowView(
                title: "Total charged",
                value: viewModel.totalChargedText,
                titleFont: .robotoBold,
                valueFont: .robotoBold,
                showsDivider: false,
                isHighlighted: true
            )
        }
        .padding(15)
        .background(Color.white.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay {
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.primaryGreenBorder, lineWidth: 1)
        }
    }

    private var feeInfoBanner: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(Color.primaryBlue.opacity(0.3))
                .frame(width: 32, height: 32)
                .overlay {
                    Text("C")
                        .customFont(font: .robotoBold, size: .body)
                        .foregroundStyle(.primaryBlue)
                }
            Text("Pay fees in UEXC and save on exchange costs.")
                .customFont(font: .robotoRegular, size: .body)
                .foregroundStyle(.primaryText)
            Spacer()
            Button {
                viewModel.dismissFeeInfoBanner()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.tertiaryText)
            }
        }
        .padding(12)
        .background(Color.primaryBlue.opacity(0.15))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .padding(.vertical, 8)
    }

    private var reviewOrderButton: some View {
        Button {
            viewModel.reviewOrder()
            router.push(.buyCryptoConfirm(viewModel))
        } label: {
            HStack(spacing: 8) {
                Text("Review order")
                    .customFont(font: .robotoBold, size: .headline)
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
        }
        .buttonStyle(.primary)
    }
}

// MARK: - Preview

#Preview("Buy Crypto") {
    BuyCryptoView(viewModel: BuyCryptoViewModel())
        .environmentObject(Router())
}
