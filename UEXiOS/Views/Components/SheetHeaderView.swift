//
//  SheetHeaderView.swift
//  UEXiOS
//

import SwiftUI

/// Reusable sheet header: title, close button, and optional trailing caption (e.g. "Fee (est.)").
struct SheetHeaderView: View {
    let title: String
    let onClose: () -> Void
    var bottomTrailingText: String? = nil
    var horizontalPadding: CGFloat = 20
    var topPadding: CGFloat = 20
    var bottomPadding: CGFloat = 0

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text(title)
                    .customFont(font: .robotoBold, size: .title3)
                    .foregroundStyle(.primaryText)
                
                Spacer()
                
                Button {
                    onClose()
                } label: {
                    Image(.closeIc)
                        .renderingMode(.template)
                        .resizable()
                        .scaledToFill()
                        .foregroundStyle(.primaryGrayIcons)
                        .frame(width: 16, height: 16)
                        .padding(12.5)
                        .background(Color.white.opacity(0.1))
                        .clipShape(Circle())
                }
            }
            .padding(.horizontal, horizontalPadding)
            .padding(.vertical, topPadding)

            if let bottomTrailingText, !bottomTrailingText.isEmpty {
                HStack {
                    Spacer()
                    Text(bottomTrailingText)
                        .customFont(font: .robotoRegular, size: .caption1)
                        .foregroundStyle(.tertiaryText)
                }
                .padding(.horizontal, horizontalPadding)
                .padding(.bottom, bottomPadding)
            }
        }
    }
}
