//
//  KeyValueRowView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 22.01.2026.
//

import SwiftUI

struct KeyValueRowView: View {
    let title: String
    let value: String
    var titleFont: FontName = .robotoBold
    var valueFont: FontName = .robotoRegular
    var fontSize: FontSize = .headline
    var titleColor: Color = .primaryText
    var valueColor: Color = .primaryText
    var showsDivider: Bool = true
    var showCopyButton: Bool = false
    var isHighlighted: Bool = false
    var highlightBackground: Color = Color.white.opacity(0.1)
    var highlightCornerRadius: CGFloat = 15
    var highlightVerticalPadding: CGFloat = 15
    var highlightHorizontalPadding: CGFloat = 12

    private func copyValue() {
        UIPasteboard.general.string = value
        ToastManager.shared.show(type: .success, message: "Copied to clipboard")
    }

    var body: some View {
        VStack(spacing: DesignSystem.Spacing.xxs) {
            HStack(spacing: DesignSystem.Spacing.s) {
                Text(title)
                    .customFont(font: titleFont, size: fontSize)
                    .foregroundStyle(titleColor)

                Spacer()

                HStack(spacing: 0) {
                    Text(value)
                        .customFont(font: isHighlighted ? titleFont : valueFont, size: fontSize)
                        .foregroundStyle(valueColor)
                        .lineLimit(1)
                        .multilineTextAlignment(.trailing)
                        .minimumScaleFactor(0.8)
                    
                    if showCopyButton {
                        Button {
                            copyValue()
                        } label: {
                            Image(.copyIc)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 20, height: 20)
                                .foregroundStyle(.primaryGrayIcons)
                                .frame(minWidth: 44, minHeight: 44)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(.vertical, isHighlighted ? highlightVerticalPadding : 0)
            .padding(.horizontal, isHighlighted ? highlightHorizontalPadding : 0)
            .background(isHighlighted ? highlightBackground : Color.clear)
            .clipShape(RoundedRectangle(cornerRadius: highlightCornerRadius))
            
            if showsDivider {
                Rectangle()
                    .frame(height: 1)
                    .foregroundColor(Color.primaryGreenBorder)
            }
        }
    }
}

