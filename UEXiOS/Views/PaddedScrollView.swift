//
//  PaddedScrollView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 24.11.2025.
//

import SwiftUI

struct PaddedScrollView<Content: View>: View {
    
    private let content: Content
    private let isFixedHeight: Bool
    private let ignoresSafeArea: Bool
    private var verticalPadding: CGFloat
    private var horizontalPadding: CGFloat
    
    init(
        isFixedHeight: Bool = false,
        ignoresSafeArea: Bool = true,
        verticalPadding: CGFloat = 23,
        horizontalPadding: CGFloat = 23,
        @ViewBuilder content: () -> Content
    ) {
        self.isFixedHeight = isFixedHeight
        self.ignoresSafeArea = ignoresSafeArea
        self.verticalPadding = verticalPadding
        self.horizontalPadding = horizontalPadding
        self.content = content()
    }
    
    var body: some View {
        GeometryReader { geometry in
            ScrollView {
                content
                    .padding(.horizontal, horizontalPadding)
                    .padding(.vertical, verticalPadding)
                    .frame(maxWidth: .infinity, minHeight: isFixedHeight ? geometry.size.height : nil, alignment: .leading)
            }
            .ignoresSafeArea(ignoresSafeArea ? .all : [])
            .navigationBarBackButtonHidden()
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
