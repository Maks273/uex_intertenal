//
//  EmptyStateView.swift
//  UEXiOS
//

import SwiftUI

struct EmptyStateView: View {
    let icon: Image
    let title: String
    let subtitle: String

    var spacing: CGFloat = 10
    var horizontalPadding: CGFloat = 30
    var iconStyle: EmptyStateIconStyle = .accentRoundedBackground
    var titleFont: FontName = .robotoBold
    var titleSize: FontSize = .headline
    var subtitleFont: FontName = .robotoRegular
    var subtitleSize: FontSize = .body
    var titleColor: Color = .primaryText
    var subtitleColor: Color = .primaryText

    enum EmptyStateIconStyle {
        case accentRoundedBackground
        case plain(size: CGSize, color: Color)
    }

    var body: some View {
        VStack(alignment: .center, spacing: spacing) {
            iconView
            Text(title)
                .customFont(font: titleFont, size: titleSize)
                .foregroundStyle(titleColor)
            Text(subtitle)
                .customFont(font: subtitleFont, size: subtitleSize)
                .foregroundStyle(subtitleColor)
                .multilineTextAlignment(.center)
        }
        .padding(.horizontal, horizontalPadding)
    }

    @ViewBuilder
    private var iconView: some View {
        switch iconStyle {
        case .accentRoundedBackground:
            icon
                .resizable()
                .renderingMode(.template)
                .frame(width: 30, height: 30)
                .foregroundStyle(.primaryBlue)
                .padding(.all, 8)
                .background(Color(hex: "#00408A").opacity(0.15))
                .clipShape(RoundedRectangle(cornerRadius: 15))
                .padding(.bottom, 5)
        case .plain(let size, let color):
            icon
                .resizable()
                .frame(width: size.width, height: size.height)
                .foregroundStyle(color)
        }
    }
}


