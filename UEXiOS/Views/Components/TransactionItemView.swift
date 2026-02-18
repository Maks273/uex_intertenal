//
//  TransactionItemView.swift
//  UEXiOS
//

import SwiftUI

struct TransactionItemView: View {
    let transaction: Transaction
    let iconSVG: String?
    let amountText: String
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(alignment: .center, spacing: 12) {
                if let svg = iconSVG {
                    SVGView(svgString: svg)
                        .frame(width: 34, height: 34)
                        .foregroundStyle(Color.white)
                        .tint(Color.white)
                } else {
                    TwoCircleSpinner(
                        size: 18,
                        lineWidth: 3,
                        bgColor: Color.white.opacity(0.2),
                        highlightColor: Color.primaryBlue
                    )
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(transaction.currency.code)
                        .customFont(font: .robotoBold, size: .body)
                        .foregroundStyle(.primaryText)

                    Text(transaction.formattedDate)
                        .customFont(font: .robotoRegular, size: .footnote)
                        .foregroundStyle(.tertiaryText)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 4) {
                    Text(amountText)
                        .customFont(font: .robotoBold, size: .body)
                        .foregroundStyle(.primaryText)
                        .lineLimit(1)
                        .minimumScaleFactor(0.85)

                    Text(transaction.status.capitalized)
                        .customFont(font: .robotoRegular, size: .footnote)
                        .foregroundStyle(transaction.statusColor)
                }

                Image(.arrowForwardIc)
                    .renderingMode(.template)
                    .foregroundStyle(.primaryText)
                    .padding(.leading, 6)
            }
            .padding(.horizontal, 15)
            .padding(.vertical, 15)
            .background(.white.opacity(0.08))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay {
                RoundedRectangle(cornerRadius: 15)
                    .inset(by: 0.5)
                    .stroke(.primaryGreen.opacity(0.1), lineWidth: 1)
            }
        }
        .buttonStyle(.plain)
    }
}
