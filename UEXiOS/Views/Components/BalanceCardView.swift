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
    var changePercentText: String
    var changeIsPositive: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let title = title {
                Text(title)
                    .customFont(font: .robotoBold, size: .body)
                    .foregroundStyle(.tertiaryText)
            }

            HStack(spacing: 12) {
                if let url = currencyLogoUrl {
                    RemoteImageView(imageUrl: url, currencyCode: currencyCode)
                        .frame(width: 40, height: 40)
                        .clipShape(Circle())
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text(currencyName)
                        .customFont(font: .robotoBold, size: .body)
                        .foregroundStyle(.primaryText)
                    Text(currencyCode)
                        .customFont(font: .robotoRegular, size: .body)
                        .foregroundStyle(.primaryText)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 4) {
                    Text(balanceFormatted)
                        .customFont(font: .robotoBold, size: .body)
                        .foregroundStyle(.primaryText)
                    Text(balanceUsdFormatted)
                        .customFont(font: .robotoBold, size: .body)
                        .foregroundStyle(.primaryText)
                    /*
                    if !changePercentText.isEmpty {
                        Text(changePercentText)
                            .customFont(font: .robotoRegular, size: .footnote)
                            .foregroundStyle(changeIsPositive ? Color.primaryGreen : Color.primaryRed)
                    }
                     */
                }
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
