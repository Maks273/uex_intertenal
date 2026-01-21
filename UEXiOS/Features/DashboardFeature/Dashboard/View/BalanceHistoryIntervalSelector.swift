//
//  BalanceHistoryIntervalSelector.swift
//  UEXiOS
//
//  Created by Maks Paidych on 21.01.2026.
//

import SwiftUI


//MARK: BalanceHistoryIntervalSelector
struct BalanceHistoryIntervalSelector: View {
    let selectedInterval: BalanceHistoryInterval
    let onSelect: (BalanceHistoryInterval) -> Void

    var body: some View {
        HStack(spacing: 12) {
            ForEach(BalanceHistoryInterval.allCases) { interval in
                Button {
                    onSelect(interval)
                } label: {
                    Text(interval.title)
                        .customFont(font: .robotoRegular, size: .headline)
                        .foregroundStyle(selectedInterval == interval ? .primaryText : .secondaryText)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(selectedInterval == interval ? Color.white.opacity(0.12) : Color.clear)
                        .clipShape(Capsule())
                }
            }
        }
        .frame(maxWidth: .infinity)
    }
}
