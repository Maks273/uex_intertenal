//
//  BalanceHistoryChartView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 20.01.2026.
//

import SwiftUI

//MARK: BalanceLineChartView
struct BalanceLineChartView: View {
    let points: [BalanceChartPoint]
    var lineColor: Color = .primaryBlue
    var lineWidth: CGFloat = 2

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            let values = points.map { NSDecimalNumber(decimal: $0.value).doubleValue }
            let minValue = values.min() ?? 0
            let maxValue = values.max() ?? 1
            let range = max(maxValue - minValue, 1)

            Path { path in
                guard points.count > 0 else { return }
                for index in points.indices {
                    let x = xPosition(index: index, count: points.count, width: size.width)
                    let y = yPosition(value: values[index], minValue: minValue, range: range, height: size.height)
                    if index == 0 {
                        path.move(to: CGPoint(x: x, y: y))
                    } else {
                        path.addLine(to: CGPoint(x: x, y: y))
                    }
                }
            }
            .stroke(lineColor, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round, lineJoin: .round))
        }
    }

    private func xPosition(index: Int, count: Int, width: CGFloat) -> CGFloat {
        guard count > 1 else { return width / 2 }
        let step = width / CGFloat(count - 1)
        return CGFloat(index) * step
    }

    private func yPosition(value: Double, minValue: Double, range: Double, height: CGFloat) -> CGFloat {
        let normalized = (value - minValue) / range
        let y = height * (1 - normalized)
        return y.isFinite ? y : height / 2
    }
}

