//
//  TransactionItemView.swift
//  UEXiOS
//

import SwiftUI

struct TransactionItemView: View {
    private let transaction: Transaction?
    private let title: String
    private let titleColor: Color
    private let date: String?
    private let amountText: String
    private let trailingSubtitle: String
    private let trailingSubtitleColor: Color
    private let iconSVG: String?
    private let showChevron: Bool
    private let onTap: () -> Void

    private var displayTitle: String { transaction?.currency.code ?? title }
    private var displayDate: String { transaction?.formattedDate ?? date ?? "" }
    private var displayTrailing: String {
        if let t = transaction { return t.status.capitalized }
        return trailingSubtitle
    }
    private var displayTrailingColor: Color {
        transaction?.statusColor ?? trailingSubtitleColor
    }
    private var displayTitleColor: Color {
        transaction != nil ? .primaryText : titleColor
    }

    /// For a transaction row (with chevron and status).
    init(transaction: Transaction, iconSVG: String?, amountText: String, onTap: @escaping () -> Void) {
        self.transaction = transaction
        self.title = ""
        self.titleColor = .primaryText
        self.date = nil
        self.amountText = amountText
        self.trailingSubtitle = ""
        self.trailingSubtitleColor = .tertiaryText
        self.iconSVG = iconSVG
        self.showChevron = true
        self.onTap = onTap
    }

    /// For a generic list row (e.g. hold: title, date, amount, trailing label, optional chevron).
    init(
        title: String,
        date: String?,
        amountText: String,
        trailingSubtitle: String,
        trailingSubtitleColor: Color = .tertiaryText,
        titleColor: Color = .primaryText,
        iconSVG: String?,
        showChevron: Bool,
        onTap: @escaping () -> Void
    ) {
        self.transaction = nil
        self.title = title
        self.titleColor = titleColor
        self.date = date
        self.amountText = amountText
        self.trailingSubtitle = trailingSubtitle
        self.trailingSubtitleColor = trailingSubtitleColor
        self.iconSVG = iconSVG
        self.showChevron = showChevron
        self.onTap = onTap
    }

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
                    Text(displayTitle)
                        .customFont(font: .robotoBold, size: .body)
                        .foregroundStyle(.primaryText)

                    Text(displayDate)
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

                    Text(displayTrailing)
                        .customFont(font: .robotoRegular, size: .footnote)
                        .foregroundStyle(displayTrailingColor)
                }

                if showChevron {
                    Image(.arrowForwardIc)
                        .renderingMode(.template)
                        .foregroundStyle(.primaryText)
                        .padding(.leading, 6)
                }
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
