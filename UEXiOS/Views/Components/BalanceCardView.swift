//
//  BalanceCardView.swift
//  UEXiOS
//

import SwiftUI

struct BalanceCardView: View {
    var title: String? = "My Balance"
    var currencyLogoUrl: URL?
    var currencyCode: String
    var currencyName: String
    var balanceFormatted: String
    var balanceUsdFormatted: String
    var holdFormattedText: String? = nil
    var changePercentText: String
    var changeIsPositive: Bool
    var imageSize: CGFloat = 28
    var colorOfCurrencyCode: Color = Color.tertiaryText
    var isBalanceHidden: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let title = title {
                Text(title)
                    .customFont(font: .robotoBold, size: .body)
                    .foregroundStyle(.tertiaryText)
            }

            HStack(spacing: 12) {
                if let url = currencyLogoUrl {
                    ZStack {
                        Circle()
                            .fill(Color.primaryGreenBorder.opacity(0.8))
                            .frame(width: imageSize + 4, height: imageSize + 4)
                        
                        RemoteImageView(imageUrl: url, currencyCode: currencyCode)
                            .frame(width: imageSize, height: imageSize)
                            .clipShape(Circle())
                    }
                    .frame(width: imageSize + 4, height: imageSize + 4)
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text(currencyName)
                        .customFont(font: .robotoBold, size: .body)
                        .foregroundStyle(.primaryText)
                    
                    Text(currencyCode)
                        .customFont(font: .robotoRegular, size: .body)
                        .foregroundStyle(colorOfCurrencyCode)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    HStack {
                        if let hold = holdFormattedText, !hold.isEmpty {
                            HStack(spacing: 4) {
                                Image(.lockIc)
                                    .foregroundStyle(.tertiaryText)
                                
                                Text(isBalanceHidden ? "***" : hold)
                                    .customFont(font: .robotoRegular, size: .footnote)
                                    .foregroundStyle(.tertiary)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.5)
                            }
                        }
                        
                        Text(isBalanceHidden ? "***" : balanceFormatted)
                            .customFont(font: .robotoBold, size: .body)
                            .foregroundStyle(.primaryText)
                            .lineLimit(1)
                            .minimumScaleFactor(0.5)
                    }
                    Text(isBalanceHidden ? "***" : balanceUsdFormatted)
                        .customFont(font: .robotoRegular, size: .footnote)
                        .foregroundStyle(.tertiaryText)
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                }
                .frame(maxWidth: .infinity, alignment: .trailing)
            }
            .padding(16)
            .background(Color.white.opacity(0.08))
            .cornerRadius(15)
            .overlay {
                RoundedRectangle(cornerRadius: 15)
                    .stroke(Color.primaryGreenBorder, lineWidth: 1)
            }
        }
    }
}

#Preview("Balance Card - Short") {
    BalanceCardView(
        title: "My Balance",
        currencyLogoUrl: nil,
        currencyCode: "BTC",
        currencyName: "Bitcoin",
        balanceFormatted: "0.00452100",
        balanceUsdFormatted: "$185.42",
        holdFormattedText: nil,
        changePercentText: "",
        changeIsPositive: false
    )
    .padding()
    .background(Color.primaryBackground)
}

#Preview("Balance Card - With image") {
    BalanceCardView(
        title: "My Balance",
        currencyLogoUrl: URL(string: "https://api.stage-copr-qtech.site/uploads/currency_logos/1741174467.png"),
        currencyCode: "XRP",
        currencyName: "Ripple",
        balanceFormatted: "1,250.50000000",
        balanceUsdFormatted: "$2,501.00",
        holdFormattedText: nil,
        changePercentText: "",
        changeIsPositive: false
    )
    .padding()
    .background(Color.primaryBackground)
}

#Preview("Balance Card - With locked") {
    BalanceCardView(
        title: "My Balance",
        currencyLogoUrl: nil,
        currencyCode: "USDT",
        currencyName: "Tether Usd",
        balanceFormatted: "5,647.52441594",
        balanceUsdFormatted: "$5,647.52",
        holdFormattedText: "100 USDT",
        changePercentText: "",
        changeIsPositive: false
    )
    .padding()
    .background(Color.primaryBackground)
}

#Preview("Balance Card - Long amount") {
    BalanceCardView(
        title: "My Balance",
        currencyLogoUrl: nil,
        currencyCode: "USD",
        currencyName: "Us Dollar",
        balanceFormatted: "193,553.38643430",
        balanceUsdFormatted: "$193,553.39",
        holdFormattedText: nil,
        changePercentText: "",
        changeIsPositive: false
    )
    .padding()
    .background(Color.primaryBackground)
}

