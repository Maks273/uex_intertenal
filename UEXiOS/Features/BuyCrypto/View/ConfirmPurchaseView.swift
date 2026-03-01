//
//  ConfirmPurchaseView.swift
//  UEXiOS
//

import SwiftUI

private struct IdentifiableURL: Identifiable, Equatable {
    let id = UUID()
    let url: URL
    static func == (lhs: IdentifiableURL, rhs: IdentifiableURL) -> Bool { lhs.url == rhs.url }
}

struct ConfirmPurchaseView: View {
    @EnvironmentObject private var router: Router
    @ObservedObject var viewModel: BuyCryptoViewModel
    @State private var presentURL: IdentifiableURL?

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
//                    rateLockBox
                    paymentDetailsSection
                    totalChargedRow
                    disclaimerText
                    confirmButton
                    Spacer(minLength: 20)
                }
            }
        }
        .onChange(of: viewModel.confirmWebViewURL) { _, newValue in
            if let url = newValue { presentURL = IdentifiableURL(url: url) }
        }
        .fullScreenCover(item: $presentURL) { item in
            DepositConfirmWebView(
                url: item.url,
                onBack: {
                    presentURL = nil
                    viewModel.confirmWebViewURL = nil
                },
                onPaymentSuccess: {
                    presentURL = nil
                    viewModel.confirmWebViewURL = nil
                    Task {
                        await viewModel.proceedExchange()
                        if viewModel.step == .complete {
                            let exchangeVM = ExchangeViewModel(api: viewModel.api ?? MockApiManager())
                            exchangeVM.configureAsPurchaseComplete(
                                youReceived: viewModel.youReceiveSummaryText,
                                totalCharged: viewModel.totalChargedText
                            )
                            router.push(.exchangeComplete(exchangeVM))
                        }
                    }
                },
                onPaymentError: { message in
                    presentURL = nil
                    viewModel.confirmWebViewURL = nil
                    ToastManager.shared.show(type: .error, message: message)
                }
            )
            .environmentObject(router)
        }
        .background(
            Image(.background2Ic)
                .resizable()
                .ignoresSafeArea()
                .scaledToFill()
        )
        .navigationBarHidden(true)
        .overlay {
            if viewModel.showTwoFactorOverlay {
                TwoFactorWithdrawOverlay(
                    onCancel: { viewModel.showTwoFactorOverlay = false },
                    onVerifyAndConfirm: { twoFactorCode in
                        viewModel.showTwoFactorOverlay = false
                        Task {
                            await viewModel.executeExchangeAfterDeposit(oneTimePassword: twoFactorCode)
                            if viewModel.step == .complete {
                                router.pop()
                                let exchangeVM = ExchangeViewModel(api: viewModel.api ?? MockApiManager())
                                exchangeVM.configureAsPurchaseComplete(
                                    youReceived: viewModel.youReceiveSummaryText,
                                    totalCharged: viewModel.totalChargedText
                                )
                                router.push(.exchangeComplete(exchangeVM))
                            }
                        }
                    }
                )
            }
        }
        .toastable()
    }

    private var transactionDetailsSection: some View {
        KeyValueListView(backgroundColor: .clear) {
            KeyValueRowView(title: "You Receive", value: viewModel.youReceiveSummaryText, valueColor: .primaryGreen, showsDivider: true)
            KeyValueRowView(title: "Rate", value: viewModel.rateText, showsDivider: true)
            KeyValueRowView(title: "Exchange Fee", value: viewModel.exchangeFeeDisplay, showsDivider: false)
        }
    }

//    private var rateLockBox: some View {
//        HStack {
//            Text("Rate locked for \(viewModel.rateLockText)")
//                .customFont(font: .robotoRegular, size: .footnote)
//                .foregroundStyle(.white)
//        }
//        .frame(maxWidth: .infinity)
//        .padding(.vertical, 10)
//        .background(Color.primaryGreen.opacity(0.1))
//        .clipShape(RoundedRectangle(cornerRadius: 10))
//        .overlay(
//            RoundedRectangle(cornerRadius: 10)
//                .stroke(Color.primaryGreenBorder.opacity(0.3), lineWidth: 1)
//        )
//    }

    private var paymentDetailsSection: some View {
        KeyValueListView(backgroundColor: .clear) {
            KeyValueRowView(title: "Payment Method",
                            value: viewModel.paymentMethodLabel,
                            showsDivider: true)
            KeyValueRowView(title: "You pay", value: viewModel.youPaySummaryText, showsDivider: true)
            KeyValueRowView(title: "Deposit fee", value: viewModel.depositFeeText, showsDivider: false)
        }
    }

    private var totalChargedRow: some View {
        BottomSummaryContainer(title: "Total Charged",
                               value: viewModel.totalChargedText)
    }

    private var disclaimerText: some View {
        Text("* Your crypto will be delivered instantly after payment confirmation. This transaction is secured and encrypted.")
            .customFont(font: .robotoRegular, size: .footnote)
            .foregroundStyle(.tertiaryText)
            .padding(.horizontal, 24)
    }

    private var confirmButton: some View {
        PrimaryActionButton(
            title: "Confirm & Pay",
            loadingState: (viewModel.isConfirmUrlLoading || viewModel.isExchangeExecuting) ? .loading : nil,
            verticalPaddingsForText: 5
        ) {
            Task {
                if viewModel.payWithBalanceSelected {
                    await viewModel.proceedExchange()
                    if viewModel.step == .complete {
                        router.pop()
                        let exchangeVM = ExchangeViewModel(api: viewModel.api ?? MockApiManager())
                        exchangeVM.configureAsPurchaseComplete(
                            youReceived: viewModel.youReceiveSummaryText,
                            totalCharged: viewModel.totalChargedText
                        )
                        router.push(.exchangeComplete(exchangeVM))
                    }
                } else {
                    await viewModel.requestConfirmUrl()
                }
            }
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
