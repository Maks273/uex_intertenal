//
//  BalanceHistoryModels.swift
//  UEXiOS
//
//  Created by Maks Paidych on 20.01.2026.
//

import Foundation

enum BalanceHistoryInterval: String, CaseIterable, Identifiable {
    case week = "7d"
    case month = "30d"
    case sixMonth = "180d"
    case year = "365d"
    //case all = "all"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .week: return "1w"
        case .month: return "1m"
        case .sixMonth: return "6m"
        case .year: return "1y"
      //  case .all: return "All"
        }
    }
}

struct BalanceChartPoint: Identifiable {
    let id = UUID()
    let date: Date
    let value: Decimal
    let currency: String
    
    var formattedDate: String {
        date.formatted(
            .dateTime
                .day()
                .month(.abbreviated)
                .year()
        )
    }
    
    var formattedValue: String {
        let number = NSDecimalNumber(decimal: value)
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = currency
        return formatter.string(from: number) ?? "—"
    }
}

