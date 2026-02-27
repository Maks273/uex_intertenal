//
//  CryptoWalletDetailView.swift
//  UEXiOS
//

import SwiftUI

struct CryptoWalletDetailView: View {
    @EnvironmentObject private var router: Router
    @StateObject private var viewModel: CryptoWalletDetailViewModel
    @State private var selectedTransaction: Transaction?
    @State private var selectedHoldItem: HoldItemWrapper?
    @State private var selectedHoldIndex: Int = 0

    private static let cryptoDetailBarHeight: CGFloat = 105
    private static let bottomBarTotalHeight: CGFloat = cryptoDetailBarHeight

    /// True when this wallet is UEX or UEXC — we hide the bottom action bar (Send/Receive/Exchange/Buy/Sell).
    private var isUexOrUexc: Bool {
        let code = viewModel.currencyCode.uppercased()
        return code == "UEXC" || code == "UEX" || code == "$UEX"
    }
    
    init(viewModel: CryptoWalletDetailViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }


    var body: some View {
        ZStack(alignment: .bottom) {
            VStack(alignment: .leading, spacing: 0) {
                header
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        if viewModel.walletDetailType != .fiat {
                            priceSection
                            chartSection
                        }
                        balanceCard
                        tabSelector
                        tabContent
                    }
                    .padding(.horizontal, 23)
                    .padding(.bottom, isUexOrUexc ? 24 : Self.bottomBarTotalHeight + 24)
                }
                
                Spacer()
            }
            
            if !isUexOrUexc {
                cryptoDetailBottomBar
            }
        }
        .ignoresSafeArea(edges: .bottom)
        .toastable()
        .task {
            await viewModel.loadAll()
        }
        .background(
            Image(.background2Ic)
                .resizable()
                .ignoresSafeArea()
                .scaledToFill()
        )
        .navigationBarBackButtonHidden(true)
        .sheet(item: $selectedTransaction) { transaction in
            TransactionDetailsView(
                viewModel: TransactionDetailsViewModel(api: viewModel.api, transaction: transaction),
                isPresented: Binding(
                    get: { selectedTransaction != nil },
                    set: { if !$0 { selectedTransaction = nil } }
                )
            )
        }
        .sheet(item: $selectedHoldItem) { wrapper in
            HoldDetailSheetView(hold: wrapper.hold, currencyCode: viewModel.currencyCode, onDismiss: { selectedHoldItem = nil })
        }
    }

    private var header: some View {
        HStack {
            Button {
                router.pop()
            } label: {
                Image(.backIc)
                    .padding(.leading, 23)
            }
            Spacer()
            Text("\(viewModel.currencyName) (\(viewModel.currencyCode))")
                .customFont(font: .robotoBold, size: .headline)
                .foregroundStyle(.primaryText)
            Spacer()
            Color.clear
                .frame(width: 44, height: 44)
                .padding(.trailing, 23)
        }
        .padding(.bottom, 12)
    }

    private var priceSection: some View {
        HStack {
            Spacer()
            VStack(alignment: .center, spacing: 4) {
                Text(viewModel.priceText)
                    .customFont(font: .robotoBold, size: .title2)
                    .foregroundStyle(.primaryText)
                Text(viewModel.changePercentText)
                    .customFont(font: .robotoRegular, size: .body)
                    .foregroundStyle(viewModel.changeIsPositive ? Color.primaryGreen : Color.primaryRed)
            }
            Spacer()
        }
    }

    private var chartSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            BalanceLineChartView(
                points: viewModel.chartPoints,
                lineColor: viewModel.changeIsPositive ? .primaryGreen : .primaryRed
            )
            .frame(height: 120)
            .opacity(viewModel.chartLoading ? 0.5 : 1)
            .overlay {
                if viewModel.chartLoading {
                    TwoCircleSpinner(
                        size: 18,
                        lineWidth: 3,
                        bgColor: Color.white.opacity(0.2),
                        highlightColor: Color.primaryBlue
                    )
                }
            }
            
            Rectangle()
                .fill(Color.white.opacity(0.1))
                .frame(height: 1)
                .padding(.vertical, 5)

            HStack() {
                ForEach(CryptoWalletChartInterval.allCases) { interval in
                    Spacer()
                    Button {
                        viewModel.selectChartInterval(interval)
                    } label: {
                        Text(interval.rawValue == "all_time" ? "All" : interval.rawValue)
                            .customFont(font: .robotoRegular, size: .headline)
                            .foregroundStyle(viewModel.selectedChartInterval == interval ? .white : .tertiaryText)
                            .padding(.horizontal, 11)
                            .padding(.vertical, 6)
                            .background(viewModel.selectedChartInterval == interval ? Color.white.opacity(0.1) : Color.clear)
                            .clipShape(RoundedRectangle(cornerRadius: 15))
                    }
                    .buttonStyle(.plain)
                    Spacer()
                }
            }
            .frame(maxWidth: .infinity)
        }
    }

    private var balanceCard: some View {
        BalanceCardView(
            title: "My Balance",
            currencyLogoUrl: viewModel.balance.currency.logoUrl,
            currencyCode: viewModel.currencyCode,
            currencyName: viewModel.currencyName,
            balanceFormatted: viewModel.balanceFormatted,
            balanceUsdFormatted: viewModel.balanceUsdFormatted,
            holdFormattedText: viewModel.holdFormattedText,
            changePercentText: viewModel.walletDetailType == .fiat ? "" : viewModel.changePercentText,
            changeIsPositive: viewModel.changeIsPositive
        )
    }

    private var effectiveTab: CryptoWalletDetailTab {
        viewModel.availableTabs.contains(viewModel.selectedTab)
            ? viewModel.selectedTab
            : (viewModel.availableTabs.first ?? .history)
    }

    private var tabSelector: some View {
        CustomHorizontalSelector(
            options: viewModel.availableTabs,
            selectedOption: effectiveTab,
            baseLineHorizontalInset: 0,
            disableScroll: true,
            title: { $0.rawValue },
            onSelect: { viewModel.selectedTab = $0 }
        )
    }

    private var bottomBarButtonSpacing: CGFloat {
        switch viewModel.walletDetailType {
        case .crypto: return 15
        case .fiat, .commodities: return 30
        }
    }

    private var cryptoDetailBottomBar: some View {
        HStack(spacing: 0) {
            Spacer(minLength: 0)
            HStack(alignment: .center, spacing: bottomBarButtonSpacing) {
                switch viewModel.walletDetailType {
                case .crypto:
                    cryptoDetailBarButton(title: "Send", icon: Image(.sendCryptoIc), isHighlighted: false) {
                        router.push(.sendCryptoSelectNetwork(SendCryptoViewModel(api: viewModel.api, preselectedBalance: viewModel.balance)))
                    }
                    cryptoDetailBarButton(title: "Receive", icon: Image(.receiveCryptoIc), isHighlighted: false) {
                        router.push(.receiveCryptoStep2(ReceiveCryptoViewModel(api: viewModel.api, preselectedBalance: viewModel.balance)))
                    }
                    cryptoDetailBarButton(title: "Exchange", icon: Image(.exchangeIc), isHighlighted: false) {
                        router.push(.exchangeCreate(ExchangeViewModel(api: viewModel.api, preselectedFromCurrencyCode: viewModel.currencyCode)))
                    }
                    cryptoDetailBarButton(title: "Buy", icon: Image(.cartIc), isHighlighted: true) {
                        let buyVm = BuyCryptoViewModel()
                        buyVm.api = viewModel.api
                        buyVm.receiveCryptoCode = viewModel.currencyCode
                        router.push(.buyCrypto(buyVm))
                    }
                    cryptoDetailBarButton(title: "Sell", icon: Image(.bankIc), isHighlighted: false) {
                        ToastManager.shared.show(type: .info, message: "Sell is coming soon.")
                    }
                case .fiat:
                    cryptoDetailBarButton(title: "Deposit Cash", icon: Image(.arrowLeftdownWhiteIc), isHighlighted: true) {
                        router.push(.depositCashStart(DepositCashViewModel(api: viewModel.api, preselectedCurrencyCode: viewModel.currencyCode)))
                    }
                    cryptoDetailBarButton(title: "Withdraw Cash", icon: Image(.withdrawDashboardIc), isHighlighted: false) {
                        router.push(.withdrawCashStart(WithdrawCashViewModel(api: viewModel.api, userEmail: nil, preselectedCurrencyCode: viewModel.currencyCode)))
                    }
                    cryptoDetailBarButton(title: "Exchange", icon: Image(.exchangeIc), isHighlighted: false) {
                        router.push(.exchangeCreate(ExchangeViewModel(api: viewModel.api, preselectedFromCurrencyCode: viewModel.currencyCode)))
                    }
                case .commodities:
                    cryptoDetailBarButton(title: "Order delivery", icon: Image(systemName: "shippingbox.fill"), isHighlighted: false) {
                        ToastManager.shared.show(type: .info, message: "Order delivery is coming soon.")
                    }
                    cryptoDetailBarButton(title: "Exchange", icon: Image(.exchangeIc), isHighlighted: true) {
                        router.push(.exchangeCreate(ExchangeViewModel(api: viewModel.api, preselectedFromCurrencyCode: viewModel.currencyCode)))
                    }
                }
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 12)
        .padding(.top, 8)
        .padding(.bottom, 30)
        .frame(height: Self.cryptoDetailBarHeight)
        .frame(maxWidth: .infinity)
        .background(
            ZStack {
                Rectangle()
                    .fill(.ultraThinMaterial)
                    .opacity(1.0)
                Color(hex: "#000610").opacity(0.08)
               
            }
        )
        .clipShape(UnevenRoundedRectangle(
            topLeadingRadius: 25,
            bottomLeadingRadius: 0,
            bottomTrailingRadius: 0,
            topTrailingRadius: 25
        ))
    }

    /// Fixed width per button so the bar content is sized by count and centered for all three types (2/3/5 buttons).
    private static let bottomBarButtonWidth: CGFloat = 56

    private func cryptoDetailBarButton(title: String, icon: Image, isHighlighted: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 8) {
                icon
                    .renderingMode(.template)
                    .resizable()
                    .foregroundStyle(.white)
                    .frame(width: 20, height: 20)
                    .padding(15)
                    .background(isHighlighted ? Color.primaryBlue : Color.white.opacity(0.12))
                    .clipShape(Circle())
                
                Text(title)
                    .customFont(font: .robotoMedium, size: .caption3)
                    .foregroundStyle(.primaryText)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .frame(width: Self.bottomBarButtonWidth)
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private var tabContent: some View {
        switch effectiveTab {
        case .history:
            historyContent
        case .about:
            aboutContent
        case .hold:
            holdContent
        }
    }

    private var historyContent: some View {
        VStack(alignment: .leading, spacing: 12) {
            if viewModel.transactionsLoading && viewModel.transactions.isEmpty {
                TwoCircleSpinner(size: 48, lineWidth: 8, bgColor: Color.gray.opacity(0.3), highlightColor: Color.blue)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 40)
            } else if viewModel.transactions.isEmpty {
                EmptyStateView(
                    icon: Image(.exchangeIc),
                    title: "Your transactions will appear here",
                    subtitle: "All your transactions will be displayed on this page as soon as you start making transactions",
                    spacing: 10,
                    horizontalPadding: 24,
                    iconStyle: .accentRoundedBackground,
                    titleFont: .robotoBold,
                    titleSize: .headline,
                    subtitleFont: .robotoRegular,
                    subtitleSize: .body,
                    titleColor: .primaryText,
                    subtitleColor: .primaryText
                )
                .frame(maxWidth: .infinity)
                .padding(.vertical, 40)
            } else {
                ForEach(viewModel.transactions) { transaction in
                    TransactionItemView(
                        transaction: transaction,
                        iconSVG: viewModel.getTransactionTypeSVG(for: transaction),
                        amountText: viewModel.transactionAmountText(transaction),
                        onTap: { selectedTransaction = transaction }
                    )
                    .onAppear {
                        if transaction.id == viewModel.transactions.last?.id {
                            Task { await viewModel.loadNextPage() }
                        }
                    }
                }
            }
        }
    }

    @ViewBuilder
    private var aboutContent: some View {
        switch viewModel.walletDetailType {
        case .crypto:
            cryptoAboutContent
        case .commodities:
            commoditiesAboutContent
        case .fiat:
            aboutEmptyState
        }
    }

    private var cryptoAboutContent: some View {
        VStack(alignment: .leading, spacing: 10) {
            if viewModel.aboutLoading {
                TwoCircleSpinner(size: 48, lineWidth: 8, bgColor: Color.gray.opacity(0.3), highlightColor: Color.blue)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 40)
            } else if let info = viewModel.aboutInfo {
                let hasStats = info.marketCap != nil || info.circulatingSupply != nil || info.totalSupply != nil
                let securityText = info.contractSecurity ?? "No significant risks found"
                let honeypotText = info.honeypotRisk ?? "No significant risks found"
                if hasStats {
                    Text("Stats")
                        .customFont(font: .robotoBold, size: .body)
                        .foregroundStyle(.tertiaryText)
                    VStack(alignment: .leading, spacing: 0) {
                        if let marketCap = info.marketCap {
                            aboutRow("Market cap", marketCap)
                        }
                        if let circ = info.circulatingSupply {
                            aboutRow("Circulating Supply", circ)
                        }
                        if let total = info.totalSupply {
                            aboutRow("Total Supply", total)
                        }
                    }
                    .padding(15)
                    .background(Color.white.opacity(0.08))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .overlay {
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.primaryGreenBorder, lineWidth: 1)
                    }
                }
                Text("Contract security")
                    .customFont(font: .robotoBold, size: .body)
                    .foregroundStyle(.tertiaryText)
                aboutCheckCard(value: securityText)
                Text("Honeypot risk")
                    .customFont(font: .robotoBold, size: .body)
                    .foregroundStyle(.tertiaryText)
                aboutCheckCard(value: honeypotText)
            } else {
                aboutEmptyState
            }
        }
    }

    private var aboutEmptyState: some View {
        Text("No information available")
            .customFont(font: .robotoRegular, size: .body)
            .foregroundStyle(.tertiaryText)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 40)
    }

    private var commoditiesAboutContent: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Asset overview")
                .customFont(font: .robotoBold, size: .body)
                .foregroundStyle(.tertiaryText)
            VStack(alignment: .leading, spacing: 8) {
                Text("\(viewModel.currencyName) (\(viewModel.currencyCode))")
                    .customFont(font: .robotoBold, size: .body)
                    .foregroundStyle(.primaryText)
                Text("Is a globally traded precious metal and a traditional store of value. Prices reflect the international spot market.")
                    .customFont(font: .robotoRegular, size: .body)
                    .foregroundStyle(.primaryText)
            }
            .padding(15)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.white.opacity(0.08))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay {
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.primaryGreenBorder, lineWidth: 1)
            }

            Text("Stats")
                .customFont(font: .robotoBold, size: .body)
                .foregroundStyle(.tertiaryText)
            VStack(alignment: .leading, spacing: 0) {
                aboutRow("Spot price", viewModel.priceText + " / oz")
                aboutRow("24h change", viewModel.changePercentText)
                aboutRow("Currency", "USD")
                aboutRow("Unit", "Troy ounce (oz)")
            }
            .padding(15)
            .background(Color.white.opacity(0.08))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay {
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.primaryGreenBorder, lineWidth: 1)
            }

            Text("Delivery")
                .customFont(font: .robotoBold, size: .body)
                .foregroundStyle(.tertiaryText)
            VStack(alignment: .leading, spacing: 0) {
                aboutRow("Digital ownership", "Available")
                aboutRow("Physical delivery", "Coming soon")
                aboutRow("Premium", "Applies to physical delivery")
            }
            .padding(15)
            .background(Color.white.opacity(0.08))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay {
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.primaryGreenBorder, lineWidth: 1)
            }
        }
    }

    private func aboutRow(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label)
                .customFont(font: .robotoRegular, size: .body)
                .foregroundStyle(.primaryText)
            Spacer()
            Text(value)
                .customFont(font: .robotoBold, size: .body)
                .foregroundStyle(.primaryText)
        }
        .padding(.vertical, 8)
    }

    private func aboutCheckCard(value: String) -> some View {
        HStack(alignment: .center, spacing: 12) {
            Image(.verifiedIc)
                .resizable()
                .frame(width: 20, height: 20)
            VStack(alignment: .leading, spacing: 5) {
                Text(value)
                    .customFont(font: .robotoBold, size: .body)
                    .foregroundStyle(.primaryText)
                Text("Scanned by Binance Security Aggregator")
                    .customFont(font: .robotoRegular, size: .footnote)
                    .foregroundStyle(.primaryText)
            }
            Spacer()
        }
        .padding(16)
        .background(Color.white.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay {
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.primaryGreenBorder, lineWidth: 1)
        }
    }

    private var holdContent: some View {
        VStack(alignment: .leading, spacing: 12) {
            if viewModel.holdsLoading {
                TwoCircleSpinner(size: 48, lineWidth: 8, bgColor: Color.gray.opacity(0.3), highlightColor: Color.blue)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 40)
            } else if viewModel.holdsForCurrency.isEmpty {
                let (icon, title, subtitle): (Image, String, String) = {
                    switch viewModel.walletDetailType {
                    case .commodities:
                        return (
                            Image(systemName: "shippingbox.fill"),
                            "No assets on hold.",
                            "Assets that are temporarily reserved, pending, or restricted will appear here."
                        )
                    case .crypto, .fiat:
                        return (
                            Image(.lockIc),
                            "No funds on hold",
                            "Funds that are temporarily restricted or pending will appear here."
                        )
                    }
                }()
                EmptyStateView(
                    icon: icon,
                    title: title,
                    subtitle: subtitle,
                    spacing: 10,
                    horizontalPadding: 24,
                    iconStyle: .accentRoundedBackground,
                    titleFont: .robotoBold,
                    titleSize: .headline,
                    subtitleFont: .robotoRegular,
                    subtitleSize: .body,
                    titleColor: .primaryText,
                    subtitleColor: .primaryText
                )
                .frame(maxWidth: .infinity)
                .padding(.vertical, 40)
            } else {
                let indices = Array(viewModel.holdsForCurrency.indices)
                let clampedIndex = min(selectedHoldIndex, max(0, viewModel.holdsForCurrency.count - 1))
                CustomHorizontalSelector(
                    options: indices,
                    selectedOption: clampedIndex,
                    baseLineHorizontalInset: 0,
                    disableScroll: true,
                    title: { viewModel.holdsForCurrency[$0].typeName ?? "Hold" },
                    onSelect: { idx in
                        selectedHoldIndex = idx
                        selectedHoldItem = HoldItemWrapper(hold: viewModel.holdsForCurrency[idx])
                    }
                )
            }
        }
    }
}

// MARK: - Preview

private func previewBalance(currencyType: String, name: String, code: String, balance: String, balanceUsd: String, decimal: Int = 8) -> Balance {
    let currency = BalanceCurrency(
        id: 10,
        name: name,
        code: code,
        symbol: code.prefix(1).description,
        decimal: decimal,
        logo: "\(code.lowercased()).png",
        type: currencyType,
        isBase: true,
        network: code,
        chainIcon: nil,
        chainTitle: nil,
        chainShortName: nil
    )
    return Balance(
        id: 10,
        balance: balance,
        balanceUsd: balanceUsd,
        sort: 1,
        currency: currency,
        address: nil,
        hash: nil
    )
}

#Preview("Crypto") {
    let balance = previewBalance(
        currencyType: "crypto",
        name: "Bitcoin",
        code: "BTC",
        balance: "0.00452100",
        balanceUsd: "185.42"
    )
    let viewModel = CryptoWalletDetailViewModel(balance: balance, api: MockApiManager())
    return NavigationStack {
        CryptoWalletDetailView(viewModel: viewModel)
    }
    .environmentObject(Router())
}

#Preview("Fiat") {
    let balance = previewBalance(
        currencyType: "fiat",
        name: "United States dollar",
        code: "USD",
        balance: "10508",
        balanceUsd: "1508",
        decimal: 2
    )
    let viewModel = CryptoWalletDetailViewModel(balance: balance, api: MockApiManager())
    return NavigationStack {
        CryptoWalletDetailView(viewModel: viewModel)
    }
    .environmentObject(Router())
}

#Preview("Commodities") {
    let balance = previewBalance(
        currencyType: "commodities",
        name: "Gold",
        code: "XAU",
        balance: "0.4170921",
        balanceUsd: "200",
        decimal: 7
    )
    let viewModel = CryptoWalletDetailViewModel(balance: balance, api: MockApiManager())
    return NavigationStack {
        CryptoWalletDetailView(viewModel: viewModel)
    }
    .environmentObject(Router())
}

private struct HoldItemWrapper: Identifiable {
    let id = UUID()
    let hold: UexHoldItem
}

struct HoldDetailSheetView: View {
    let hold: UexHoldItem
    let currencyCode: String
    let onDismiss: () -> Void

    private var currencyEntry: UexHoldCurrency? {
        hold.currencies?.first { $0.currencyCode == currencyCode }
    }

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 20) {
                Text("These funds can't be used until the hold is released.")
                    .customFont(font: .robotoRegular, size: .body)
                    .foregroundStyle(.tertiaryText)
                let amount = currencyEntry?.amount?.value
                let totalStr = amount.map { "\(NumberFormatterCache.amount.string(from: $0 as NSDecimalNumber) ?? "\($0)") \(currencyCode)" } ?? "—"
                Text("Total on hold: \(totalStr)")
                    .customFont(font: .robotoBold, size: .title3)
                    .foregroundStyle(.primaryText)
                VStack(alignment: .leading, spacing: 12) {
                    detailRow("Type", hold.typeName ?? "Hold")
                    if let amt = currencyEntry?.amount?.value {
                        detailRow("Amount", "\(NumberFormatterCache.amount.string(from: amt as NSDecimalNumber) ?? "\(amt)") \(currencyCode)")
                    }
                    if let days = hold.holdDays?.value {
                        detailRow("Processing time", "up to \(days) days")
                    }
                }
                Spacer()
            }
            .padding(23)
            .background(Color.primaryBackground)
            .navigationTitle("Funds on hold")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button {
                        onDismiss()
                    } label: {
                        Image(systemName: "xmark")
                    }
                }
            }
        }
    }

    private func detailRow(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label)
                .customFont(font: .robotoRegular, size: .body)
                .foregroundStyle(.tertiaryText)
            Spacer()
            Text(value)
                .customFont(font: .robotoRegular, size: .body)
                .foregroundStyle(.primaryText)
        }
    }
}
