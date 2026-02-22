//
//  KeyValueListView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 22.01.2026.
//

import SwiftUI

struct KeyValueListView<Content: View>: View {
    private let content: Content
    private let padding: CGFloat
    private let cornerRadius: CGFloat
    private var backgroundColor: Color? = .clear
    private let borderColor: Color
    private let borderWidth: CGFloat
    
    init(
        padding: CGFloat = 12,
        cornerRadius: CGFloat = 12,
        backgroundColor: Color = .primaryBackground,
        borderColor: Color = .clear,
        borderWidth: CGFloat = 0,
        @ViewBuilder content: () -> Content
    ) {
        self.padding = padding
        self.cornerRadius = cornerRadius
        self.backgroundColor = backgroundColor
        self.borderColor = borderColor
        self.borderWidth = borderWidth
        self.content = content()
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spacing.xxs) {
            content
        }
        .padding(padding)
        .background(backgroundColor)
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
        .overlay(
            RoundedRectangle(cornerRadius: cornerRadius)
                .stroke(borderColor, lineWidth: borderWidth)
        )
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

