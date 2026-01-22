//
//  WarningBannerView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 22.01.2026.
//

import SwiftUI

struct WarningBannerView: View {
    enum Style {
        case regular
        case compact
    }
    
    let text: String
    let style: Style
    
    init(text: String, style: Style = .regular) {
        self.text = text
        self.style = style
    }
    
    var body: some View {
        HStack(alignment: .center, spacing: style == .regular ? DesignSystem.Spacing.m : DesignSystem.Spacing.sm) {
            if style == .regular {
                ZStack {
                    Circle()
                        .fill(Color.primaryYellow.opacity(0.2))
                        .frame(width: 23, height: 23)
                    
                    Circle()
                        .fill(Color.primaryYellow)
                        .frame(width: 21, height: 21)
                    
                    Image(systemName: "exclamationmark")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(Color.black.opacity(0.8))
                }
            } else {
                Circle()
                    .fill(Color.primaryYellow)
                    .frame(width: 20, height: 20)
                    .overlay(
                        Image(systemName: "exclamationmark")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(Color.black.opacity(0.8))
                    )
            }
            
            Text(text)
                .customFont(font: .robotoRegular, size: .body)
                .foregroundStyle(.primaryText)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, style == .regular ? DesignSystem.Spacing.lg : DesignSystem.Spacing.m)
        .padding(.horizontal, style == .regular ? DesignSystem.Spacing.xl : DesignSystem.Spacing.sm)
        .background(Color.primaryYellow.opacity(DesignSystem.Opacity.soft))
        .clipShape(RoundedRectangle(cornerRadius: style == .regular ? DesignSystem.Radius.m : DesignSystem.Radius.l))
    }
}

