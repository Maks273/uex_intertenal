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
    private let ignoresKeyboardSafeArea: Bool
    private let onRefresh: (() async -> Void)?
    private var verticalPadding: CGFloat
    private var horizontalPadding: CGFloat
    
    init(
        isFixedHeight: Bool = false,
        ignoresSafeArea: Bool = true,
        ignoresKeyboardSafeArea: Bool = false,
        onRefresh: (() async -> Void)? = nil,
        verticalPadding: CGFloat = 23,
        horizontalPadding: CGFloat = 23,
        @ViewBuilder content: () -> Content
    ) {
        self.isFixedHeight = isFixedHeight
        self.ignoresSafeArea = ignoresSafeArea
        self.ignoresKeyboardSafeArea = ignoresKeyboardSafeArea
        self.onRefresh = onRefresh
        self.verticalPadding = verticalPadding
        self.horizontalPadding = horizontalPadding
        self.content = content()
    }
    
    var body: some View {
        GeometryReader { geometry in
            let fixedMinHeight: CGFloat? = isFixedHeight ? geometry.size.height : nil

            if let onRefresh {
                ScrollView {
                    content
                        .padding(.horizontal, horizontalPadding)
                        .padding(.vertical, verticalPadding)
                        .frame(maxWidth: .infinity, minHeight: fixedMinHeight, alignment: .topLeading)
                }
                .scrollDismissesKeyboard(.interactively)
                .refreshable { await onRefresh() }
                .ignoresSafeArea(ignoresSafeArea ? .all : [])
                .ignoresSafeArea(ignoresKeyboardSafeArea ? .keyboard : [], edges: .bottom)
                .navigationBarBackButtonHidden()
                .navigationBarTitleDisplayMode(.inline)
            } else {
                ScrollView {
                    content
                        .padding(.horizontal, horizontalPadding)
                        .padding(.vertical, verticalPadding)
                        .frame(maxWidth: .infinity, minHeight: fixedMinHeight, alignment: .topLeading)
                }
                .scrollDismissesKeyboard(.interactively)
                .ignoresSafeArea(ignoresSafeArea ? .all : [])
                .ignoresSafeArea(ignoresKeyboardSafeArea ? .keyboard : [], edges: .bottom)
                .navigationBarBackButtonHidden()
                .navigationBarTitleDisplayMode(.inline)
            }
        }
    }
}
