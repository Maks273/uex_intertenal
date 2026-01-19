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
    
    var body: some View {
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
                            .padding(.horizontal, 6)
                    }
                }
            }
        }
    }
}
