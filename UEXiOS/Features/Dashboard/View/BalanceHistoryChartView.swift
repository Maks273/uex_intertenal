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

//MARK: BalanceHistoryInlineView
struct BalanceHistoryInlineView: View {
    @ObservedObject var viewModel: DashboardViewModel
    let onCollapse: () -> Void
    let showsCollapseButton: Bool

    var body: some View {
        VStack(spacing: 10) {
            HStack {
                if viewModel.historyChangePercentValue != 0 {
                    Text(viewModel.historyChangePercentText)
                        .customFont(font: .robotoRegular, sizeValue: 14)
                        .foregroundStyle(viewModel.historyChangeIsPositive ? .green : .red)
                }
                Spacer()
                Text(viewModel.historyChangeAmountText)
                    .customFont(font: .robotoRegular, sizeValue: 14)
                    .foregroundStyle(.primaryText)

                if showsCollapseButton {
                    Button {
                        onCollapse()
                    } label: {
                        Image(.ensmall)
                    }
                    .buttonStyle(PlainButtonStyle())
                    .foregroundStyle(.primaryText)
                }
            }

            BalanceLineChartView(points: viewModel.balanceHistory)
                .frame(height: 160)
                .clipShape(RoundedRectangle(cornerRadius: 16))

            Rectangle()
                .fill(Color.white.opacity(0.12))
                .frame(height: 1)

            BalanceHistoryIntervalSelector(
                selectedInterval: viewModel.selectedHistoryInterval
            ) { interval in
                viewModel.selectHistoryInterval(interval)
            }
        }
        .onAppear {
            viewModel.handleBalanceHistoryAppear()
        }
    }
}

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
                        .customFont(font: .robotoRegular, sizeValue: 16)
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

