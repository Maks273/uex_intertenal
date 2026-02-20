//
//  ConfirmPurchaseView.swift
//  UEXiOS
//

import SwiftUI

struct ConfirmPurchaseView: View {
    @EnvironmentObject private var router: Router
    @ObservedObject var viewModel: BuyCryptoViewModel

    var body: some View {
        VStack(alignment: .center, spacing: 15) {
            UexNavigationView(title: "Confirm Your Purchase") {
                viewModel.backFromConfirm()
                router.pop()
            }
            .padding(.horizontal, 23)

            PaddedScrollView(isFixedHeight: true, verticalPadding: 0, horizontalPadding: 20) {
                VStack(alignment: .leading, spacing: 18) {
                    purchaseItemCard
                    transactionDetailsSection
                    rateLockBox
                    paymentDetailsSection
                    totalChargedRow
                    disclaimerText
                    confirmButton
                    Spacer(minLength: 20)
                }
            }
        }
        .background(
            Image(.background2Ic)
                .resizable()
                .ignoresSafeArea()
                .scaledToFill()
        )
        .navigationBarHidden(true)
    }

    private var purchaseItemCard: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(Color.primaryGreen.opacity(0.2))
                .frame(width: 44, height: 44)
                .overlay {
                    Text("T")
                        .customFont(font: .robotoBold, size: .title3)
                        .foregroundStyle(.primaryGreen)
                }
            Text("Buying Tether (\(viewModel.receiveCryptoCode))")
                .customFont(font: .robotoBold, size: .headline)
                .foregroundStyle(.primaryText)
            Spacer()
        }
        .padding(15)
        .background(Color.white.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay {
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.primaryGreenBorder, lineWidth: 1)
        }
    }

    private var transactionDetailsSection: some View {
        KeyValueListView {
            KeyValueRowView(title: "You Receive", value: viewModel.youReceiveSummaryText, valueColor: .primaryGreen, showsDivider: true)
            KeyValueRowView(title: "Rate", value: viewModel.rateText, showsDivider: false)
        }
    }

    private var rateLockBox: some View {
        HStack {
            Text("Rate locked for \(viewModel.rateLockText)")
                .customFont(font: .robotoBold, size: .body)
                .foregroundStyle(.white)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(Color.primaryGreen.opacity(0.3))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }

    private var paymentDetailsSection: some View {
        KeyValueListView {
            KeyValueRowView(title: "Payment Method", value: viewModel.paymentMethodLabel + (viewModel.paymentMethodDetailLabel.isEmpty ? "" : " / \(viewModel.paymentMethodDetailLabel)"), showsDivider: true)
            KeyValueRowView(title: "You pay", value: viewModel.youPaySummaryText, showsDivider: true)
            KeyValueRowView(title: "Fees", value: "USD \(viewModel.totalFeeText.dropFirst())", showsDivider: false)
        }
    }

    private var totalChargedRow: some View {
        KeyValueRowView(
            title: "Total Charged",
            value: "USD \(viewModel.totalChargedText.dropFirst())",
            titleFont: .robotoBold,
            valueFont: .robotoBold,
            valueColor: .primaryGreen,
            showsDivider: false,
            isHighlighted: true
        )
        .padding(15)
        .background(Color.white.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var disclaimerText: some View {
        Text("* Your crypto will be delivered instantly after payment confirmation. This transaction is secured and encrypted.")
            .customFont(font: .robotoRegular, size: .caption1)
            .foregroundStyle(.tertiaryText)
    }

    private var confirmButton: some View {
        Button {
            viewModel.confirmAndPay()
            let exchangeVM = ExchangeViewModel(api: viewModel.api ?? MockApiManager())
            exchangeVM.configureAsPurchaseComplete(
                youReceived: viewModel.youReceiveSummaryText,
                totalCharged: viewModel.totalChargedText
            )
            router.push(.exchangeComplete(exchangeVM))
        } label: {
            Text("Confirm & Pay")
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
        }
        .buttonStyle(.primary)
    }
}

// MARK: - Preview

#Preview("Confirm Purchase") {
    let vm = BuyCryptoViewModel()
    vm.selectedPaymentMethod = vm.paymentMethodItems.first
    return ConfirmPurchaseView(viewModel: vm)
        .environmentObject(Router())
}
