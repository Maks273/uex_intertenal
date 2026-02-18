//
//  CustomHorizontalSelector.swift
//  UEXiOS
//
//  Created by Maks Paidych on 16.01.2026.
//

import SwiftUI


struct CustomHorizontalSelector<Option: Hashable>: View {
    let options: [Option]
    let selectedOption: Option
    let onSelect: (Option) -> Void
    let baseLineHorizontalInset: CGFloat
    let title: (Option) -> String
    
    init(
        options: [Option],
        selectedOption: Option,
        baseLineHorizontalInset: CGFloat = 0,
        title: @escaping (Option) -> String,
        onSelect: @escaping (Option) -> Void
    ) {
        self.options = options
        self.selectedOption = selectedOption
        self.baseLineHorizontalInset = baseLineHorizontalInset
        self.title = title
        self.onSelect = onSelect
    }
    
    /// Use horizontal scroll when 3+ options so each tab fits on one line without truncation.
    private var usesScroll: Bool { options.count >= 3 }

    private var optionButtons: some View {
        HStack(spacing: 16) {
            ForEach(options, id: \.self) { option in
                Button {
                    onSelect(option)
                } label: {
                    Text(title(option))
                        .customFont(font: .robotoBold, size: .body)
                        .multilineTextAlignment(.center)
                        .lineLimit(1)
                        .foregroundColor(selectedOption == option ? .primaryBlue : .tertiaryText)
                        .padding(.horizontal, 22)
                        .padding(.bottom, 8)
                        .overlay(alignment: .bottom) {
                            Rectangle()
                                .frame(height: 1)
                                .foregroundStyle(selectedOption == option ? Color.primaryBlue : .clear)
                        }
                        .frame(minWidth: usesScroll ? 100 : nil)
                }
                .buttonStyle(.plain)
                .contentShape(Rectangle())
            }
        }
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            Rectangle()
                .frame(height: 1)
                .foregroundStyle(Color.white.opacity(0.08))
                .padding(.horizontal, baseLineHorizontalInset)

            if usesScroll {
                ScrollView(.horizontal, showsIndicators: false) {
                    optionButtons
                        .fixedSize(horizontal: true, vertical: false)
                }
            } else {
                optionButtons
            }
        }
    }
}
