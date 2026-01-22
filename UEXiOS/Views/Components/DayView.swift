//
//  DayView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 21.01.2026.
//

import SwiftUI

struct DayView: View {
    let date: Date
    let isCurrentMonth: Bool
    let isSelectedFrom: Bool
    let isSelectedTo: Bool
    let isInRange: Bool
    let onTap: () -> Void
    
    private let calendar = Calendar.current
    
    private var dayNumber: Int {
        calendar.component(.day, from: date)
    }
    
    var body: some View {
        Button(action: onTap) {
            Text("\(dayNumber)")
                .customFont(font: .robotoRegular, size: .footnote)
                .foregroundStyle(
                    isSelectedFrom || isSelectedTo ? .white :
                    isCurrentMonth ? .primaryText : .tertiaryText
                )
                .frame(width: 32, height: 32)
                .background(
                    Group {
                        if isSelectedFrom || isSelectedTo {
                            Color.primaryBlue
                        } else if isInRange {
                            Color.primaryBlue.opacity(0.3)
                        } else {
                            Color.clear
                        }
                    }
                )
                .clipShape(Circle())
        }
    }
}
