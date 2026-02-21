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
                    PaymentMethodCardView(
                        method: CashPaymentMethod(
                            type: .bank,
                            title: "Buying Tether (\(viewModel.receiveCryptoCode))"
                        ),
                        imageURL: viewModel.receiveCryptoLogoUrl
                    )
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

    private var transactionDetailsSection: some View {
        KeyValueListView {
            KeyValueRowView(title: "You Receive", value: viewModel.youReceiveSummaryText, valueColor: .primaryGreen, showsDivider: true)
            KeyValueRowView(title: "Rate", value: viewModel.rateText, showsDivider: false)
        }
    }

    private var rateLockBox: some View {
        HStack {
            Text("Rate locked for \(viewModel.rateLockText)")
                .customFont(font: .robotoRegular, size: .footnote)
                .foregroundStyle(.white)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(Color.primaryGreen.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(Color.primaryGreenBorder.opacity(0.3), lineWidth: 1)
        )
    }

    private var paymentDetailsSection: some View {
        KeyValueListView {
            KeyValueRowView(title: "Payment Method", value: viewModel.paymentMethodLabel + (viewModel.paymentMethodDetailLabel.isEmpty ? "" : " / \(viewModel.paymentMethodDetailLabel)"), showsDivider: true)
            KeyValueRowView(title: "You pay", value: viewModel.youPaySummaryText, showsDivider: true)
            KeyValueRowView(title: "Fees", value: "USD \(viewModel.totalFeeText.dropFirst())", showsDivider: false)
        }
    }

    private var totalChargedRow: some View {
        BottomSummaryContainer(title: "Total Charged",
                               value: "USD \(viewModel.totalChargedText.dropFirst())")
    }

    private var disclaimerText: some View {
        Text("* Your crypto will be delivered instantly after payment confirmation. This transaction is secured and encrypted.")
            .customFont(font: .robotoRegular, size: .footnote)
            .foregroundStyle(.tertiaryText)
            .padding(.horizontal, 24)
    }

    private var confirmButton: some View {
        PrimaryActionButton(title: "Confirm & Pay", verticalPaddingsForText: 5) {
            viewModel.confirmAndPay()
            let exchangeVM = ExchangeViewModel(api: viewModel.api ?? MockApiManager())
            exchangeVM.configureAsPurchaseComplete(
                youReceived: viewModel.youReceiveSummaryText,
                totalCharged: viewModel.totalChargedText
            )
            router.push(.exchangeComplete(exchangeVM))
        }
        .padding(.top, 12)
    }
}

// MARK: - Preview

#Preview("Confirm Purchase") {
    let vm = BuyCryptoViewModel()
    vm.selectedPaymentMethod = vm.paymentMethodItems.first
    return ConfirmPurchaseView(viewModel: vm)
        .environmentObject(Router())
}
