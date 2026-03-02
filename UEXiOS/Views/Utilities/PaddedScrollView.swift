//
//  PaddedScrollView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 24.11.2025.
//

import SwiftUI

private struct ScrollContentHeightKey: PreferenceKey {
    static var defaultValue: CGFloat { 0 }
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = max(value, nextValue())
    }
}

struct PaddedScrollView<Content: View>: View {

    private let content: Content
    private let isFixedHeight: Bool
    private let allowsScrollWhenContentGrows: Bool
    private let bottomSafeAreaInset: CGFloat?
    private let ignoresSafeArea: Bool
    private let ignoresKeyboardSafeArea: Bool
    private let onRefresh: (() async -> Void)?
    private var verticalPadding: CGFloat
    private var horizontalPadding: CGFloat

    @State private var reportedContentHeight: CGFloat = 0

    init(
        isFixedHeight: Bool = false,
        allowsScrollWhenContentGrows: Bool = false,
        bottomSafeAreaInset: CGFloat? = nil,
        ignoresSafeArea: Bool = true,
        ignoresKeyboardSafeArea: Bool = false,
        onRefresh: (() async -> Void)? = nil,
        verticalPadding: CGFloat = 23,
        horizontalPadding: CGFloat = 23,
        @ViewBuilder content: () -> Content
    ) {
        self.isFixedHeight = isFixedHeight
        self.allowsScrollWhenContentGrows = allowsScrollWhenContentGrows
        self.bottomSafeAreaInset = bottomSafeAreaInset
        self.ignoresSafeArea = ignoresSafeArea
        self.ignoresKeyboardSafeArea = ignoresKeyboardSafeArea
        self.onRefresh = onRefresh
        self.verticalPadding = verticalPadding
        self.horizontalPadding = horizontalPadding
        self.content = content()
    }

    var body: some View {
        GeometryReader { geometry in
            let inset = bottomSafeAreaInset ?? 0
            let visibleHeight = geometry.size.height - inset
            let fixedMinHeight: CGFloat? = isFixedHeight ? visibleHeight : nil
            let fixedMaxHeight: CGFloat? = (isFixedHeight && !allowsScrollWhenContentGrows) ? visibleHeight : nil
            let shouldDisableScrollWhenFits = allowsScrollWhenContentGrows && bottomSafeAreaInset != nil
            let scrollDisabled = shouldDisableScrollWhenFits && reportedContentHeight > 0 && reportedContentHeight <= visibleHeight

            let scrollViewContent = Group {
                content
                    .padding(.horizontal, horizontalPadding)
                    .padding(.vertical, verticalPadding)
                    .frame(
                        maxWidth: .infinity,
                        minHeight: fixedMinHeight,
                        maxHeight: fixedMaxHeight,
                        alignment: .topLeading
                    )
                    .overlay(alignment: .top) {
                        if shouldDisableScrollWhenFits {
                            content
                                .padding(.horizontal, horizontalPadding)
                                .padding(.vertical, verticalPadding)
                                .fixedSize(horizontal: false, vertical: true)
                                .background(
                                    GeometryReader { g in
                                        Color.clear.preference(key: ScrollContentHeightKey.self, value: g.size.height)
                                    }
                                )
                                .allowsHitTesting(false)
                        }
                    }
            }

            let scrollView = Group {
                if let onRefresh {
                    ScrollView {
                        scrollViewContent
                    }
                    .scrollBounceBehavior(.basedOnSize, axes: .vertical)
                    .scrollDismissesKeyboard(.interactively)
                    .scrollIndicators(scrollDisabled ? .hidden : .automatic, axes: .vertical)
                    .refreshable { await onRefresh() }
                } else {
                    ScrollView {
                        scrollViewContent
                    }
                    .scrollBounceBehavior(.basedOnSize, axes: .vertical)
                    .scrollDismissesKeyboard(.interactively)
                    .scrollIndicators(scrollDisabled ? .hidden : .automatic, axes: .vertical)
                }
            }
            .scrollDisabled(scrollDisabled)
            .onPreferenceChange(ScrollContentHeightKey.self) { reportedContentHeight = $0 }
            .modifier(BottomInsetModifier(inset: bottomSafeAreaInset))
            .ignoresSafeArea(ignoresSafeArea ? .all : [])
            .ignoresSafeArea(ignoresKeyboardSafeArea ? .keyboard : [], edges: .bottom)
            .navigationBarBackButtonHidden()
            .navigationBarTitleDisplayMode(.inline)

            scrollView
        }
    }
}

private struct BottomInsetModifier: ViewModifier {
    let inset: CGFloat?

    func body(content: Content) -> some View {
        if let inset, inset > 0 {
            content.safeAreaInset(edge: .bottom, spacing: 0) {
                Color.clear.frame(height: inset)
            }
        } else {
            content
        }
    }
}
