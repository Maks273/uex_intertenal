//
//  CustomHorizontalSelector.swift
//  UEXiOS
//
//  Created by Maks Paidych on 16.01.2026.
//

import SwiftUI


struct CustomHorizontalSelector: View {
    let selectedInterval: TimelineTransactionInterval
    let onSelect: (TimelineTransactionInterval) -> Void
    let baseLineHorizontalInset: CGFloat
    
    init(
        selectedInterval: TimelineTransactionInterval,
        baseLineHorizontalInset: CGFloat = 0,
        onSelect: @escaping (TimelineTransactionInterval) -> Void
    ) {
        self.selectedInterval = selectedInterval
        self.baseLineHorizontalInset = baseLineHorizontalInset
        self.onSelect = onSelect
    }
    
    var body: some View {
        ZStack(alignment: .bottom) {
            Rectangle()
                .frame(height: 1)
                .foregroundStyle(Color.white.opacity(0.08))
                .padding(.horizontal, baseLineHorizontalInset)
            
            HStack(spacing: 16) {
                ForEach(TimelineTransactionInterval.allCases, id: \.self) { option in
                    Button {
                        onSelect(option)
                    } label: {
                        VStack(alignment: .center, spacing: 8) {
                            Text(option.rawValue)
                                .customFont(font: .robotoBold, sizeValue: 14)
                                .foregroundColor(selectedInterval == option ? .primaryBlue : .tertiaryText)
                            
                            Rectangle()
                                .frame(height: 1)
                                .foregroundStyle(selectedInterval == option ? .primaryBlue : .clear)
                        }
                    }
                }
            }
        }
    }
}
