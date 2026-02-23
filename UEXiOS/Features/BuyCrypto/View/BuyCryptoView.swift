//
//  BuyCryptoView.swift
//  UEXiOS
//

import SwiftUI

struct BuyCryptoView: View {
    @EnvironmentObject private var router: Router
    @ObservedObject var viewModel: BuyCryptoViewModel
    @State private var showPayCurrencyPicker = false
    @State private var showReceiveCryptoPicker = false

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
        .task(id: viewModel.api != nil) {
            guard viewModel.api != nil else { return }
            await viewModel.loadPayCurrencies()
            await viewModel.loadReceiveCurrencies()
            await viewModel.loadBalances()
        }
        .task(id: viewModel.selectedPayCurrency?.currencyId) {
            guard viewModel.api != nil else { return }
            await viewModel.loadPaymentMethods()
        }
        .onChange(of: viewModel.payAmount) { _, _ in
            guard viewModel.api != nil else { return }
            Task { await viewModel.loadFeesLimit() }
            Task { await viewModel.loadExchangeRate() }
        }
        .onChange(of: viewModel.selectedPaymentMethod?.id) { _, _ in
            guard viewModel.api != nil else { return }
            Task { await viewModel.loadFeesLimit() }
        }
        .onChange(of: viewModel.selectedPayCurrency?.currencyId) { _, _ in
            viewModel.syncDisplayFromSelection()
            guard viewModel.api != nil else { return }
            Task { await viewModel.loadFeesLimit() }
            Task { await viewModel.loadExchangeRate() }
        }
        .onChange(of: viewModel.selectedReceiveCurrency?.id) { _, _ in
            viewModel.syncDisplayFromSelection()
            guard viewModel.api != nil else { return }
            Task { await viewModel.loadExchangeRate() }
        }
        .onChange(of: viewModel.feePaymentOption) { _, _ in
            guard viewModel.api != nil else { return }
            Task { await viewModel.loadFeesLimit() }
            Task { await viewModel.loadExchangeRate() }
        }
        .fullScreenCover(isPresented: $viewModel.showPaymentMethodSheet) {
            BuyCryptoChoosePaymentMethodSheetView(viewModel: viewModel)
                .presentationBackground(.clear)
        }
        .onChange(of: viewModel.showPaymentMethodSheet) { _, isShowing in
            guard !isShowing, viewModel.canExecuteExchangeWithBalance else { return }
            viewModel.reviewOrder()
            router.push(.buyCryptoConfirm(viewModel))
        }
        .fullScreenCover(isPresented: $showPayCurrencyPicker) {
            CurrencyPickerPopoverView(
                currencies: payCurrenciesAsExchange,
                selectedCurrency: selectedPayAsExchange,
                onSelect: { viewModel.selectPayCurrency(by: $0); showPayCurrencyPicker = false },
                onDismiss: { showPayCurrencyPicker = false },
                title: "Select currency",
                searchPlaceholder: "Search",
                showsIcon: true
            )
        }
        .fullScreenCover(isPresented: $showReceiveCryptoPicker) {
            CurrencyPickerPopoverView(
                currencies: viewModel.receiveCurrencies,
                selectedCurrency: viewModel.selectedReceiveCurrency,
                onSelect: { viewModel.selectReceiveCurrency($0); showReceiveCryptoPicker = false },
                onDismiss: { showReceiveCryptoPicker = false },
                title: "Select crypto",
                searchPlaceholder: "Search",
                showsIcon: true
            )
        }
        .background(
            Image(.background2Ic)
                .resizable()
                .ignoresSafeArea()
                .scaledToFill()
        )
        .navigationBarHidden(true)
    }

    private var payCurrenciesAsExchange: [ExchangeCurrency] {
        viewModel.payCurrencies.compactMap { opt in
            guard let cid = opt.currencyId else { return nil }
            return ExchangeCurrency(
                id: cid,
                code: opt.code,
                name: opt.name,
                symbol: opt.code,
                logo: opt.logo ?? "",
                decimal: 2,
                balance: nil,
                balanceUsd: nil
            )
        }
    }

    private var selectedPayAsExchange: ExchangeCurrency? {
        guard let c = viewModel.selectedPayCurrency, let cid = c.currencyId else { return nil }
        return ExchangeCurrency(
            id: cid,
            code: c.code,
            name: c.name,
            symbol: c.code,
            logo: c.logo ?? "",
            decimal: 2,
            balance: nil,
            balanceUsd: nil
        )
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
                    onTap: { showPayCurrencyPicker = true }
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
                    placeholder: "USDT",
                    variant: .large,
                    fieldHeight: Self.youPayRowHeight,
                    onTap: { showReceiveCryptoPicker = true }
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
            backgroundColor: .clear,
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

            if viewModel.feePaymentOption == .uexc {
                FeeBannerView(
                    text: "Paying fees in UEXC. Need more?",
                    imageURL: viewModel.uexcLogoUrl,
                    currencyCode: "UEXC",
                    showsClose: false,
                    showsBuyButton: true,
                    onBuy: {
                        let amount = viewModel.payAmount.trimmingCharacters(in: .whitespacesAndNewlines)
                        let hasAmount = !amount.isEmpty && (Double(amount) ?? 0) > 0
                        if !hasAmount {
                            let buyVm = BuyCryptoViewModel(preselectedReceiveCryptoCode: "UEXC")
                            buyVm.api = viewModel.api
                            router.push(.buyCrypto(buyVm))
                            return
                        }
                        let exchangeVm = ExchangeViewModel(api: viewModel.api ?? MockApiManager())
                        let fromCode = viewModel.selectedPayCurrency?.code ?? "USD"
                        let feeInUexc = viewModel.feePaymentOption == .uexc
                        Task {
                            await exchangeVm.prepareForConfirmFromBuyCrypto(fromCode: fromCode, fromAmount: amount, feeInUEXC: feeInUexc)
                            await MainActor.run {
                                if exchangeVm.currentStep == 2 {
                                    router.push(.exchangeConfirm(exchangeVm))
                                } else {
                                    let buyVm = BuyCryptoViewModel(preselectedReceiveCryptoCode: "UEXC")
                                    buyVm.api = viewModel.api
                                    router.push(.buyCrypto(buyVm))
                                }
                            }
                        }
                    }
                )
                .padding(.vertical, 8)
                .padding(.horizontal, -8)
            } else if !viewModel.isReceivingUexc, viewModel.showFeeInfoBanner {
                FeeBannerView(
                    text: "Pay fees in UEXC and save on exchange costs.",
                    imageURL: viewModel.uexcLogoUrl,
                    currencyCode: "UEXC",
                    showsClose: true,
                    showsBuyButton: false,
                    onClose: { viewModel.dismissFeeInfoBanner() }
                )
                .padding(.vertical, 8)
                .padding(.horizontal, -8)
            }
            BottomSummaryContainer(title: "Total", value: viewModel.totalChargedText)
            .padding(.horizontal, -8)
        }
        .padding(.horizontal, -8)
    }

    private var buyCryptoFeeOptions: [FeeOptionItem] {
        let options: [BuyCryptoFeePaymentOption] = viewModel.isReceivingUexc
            ? [.usd]
            : BuyCryptoFeePaymentOption.allCases
        return options.map { option in
            FeeOptionItem(
                id: option.rawValue,
                title: option.rawValue,
                isSelected: viewModel.feePaymentOption == option,
                onSelect: { viewModel.toggleFeePayment(to: option) }
            )
        }
    }

    private var reviewOrderButton: some View {
        PrimaryActionButton(title: "Review order", systemImageName: "chevron.right", isDisabled: !viewModel.isReviewOrderEnabled) {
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
