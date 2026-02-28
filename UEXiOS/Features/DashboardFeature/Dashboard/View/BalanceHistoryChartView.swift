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
    var showDots: Bool = true
    var minHeight: CGFloat = 120
    var maxWidth: CGFloat? = nil

    // dot styling
    private let dotRadius: CGFloat = 1.5
    private let selectedDotRadius: CGFloat = 3.5

    @State private var selectedIndex: Int? = nil

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            let values = points.map { NSDecimalNumber(decimal: $0.value).doubleValue }
            let minValue = values.min() ?? 0
            let maxValue = values.max() ?? 1
            let range = max(maxValue - minValue, 1)

            ZStack(alignment: .topLeading) {
                // LINE
                Path { path in
                    guard !points.isEmpty else { return }
                    for index in points.indices {
                        let x = xPosition(index: index, count: points.count, width: size.width)
                        let y = yPosition(value: values[index], minValue: minValue, range: range, height: size.height)
                        if index == 0 { path.move(to: CGPoint(x: x, y: y)) }
                        else { path.addLine(to: CGPoint(x: x, y: y)) }
                    }
                }
                .stroke(lineColor, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round, lineJoin: .round))

                // DOTS (tappable)
                if showDots {
                    ForEach(points.indices, id: \.self) { index in
                        let x = xPosition(index: index, count: points.count, width: size.width)
                        let y = yPosition(value: values[index], minValue: minValue, range: range, height: size.height)
                        let isSelected = (selectedIndex == index)
                        
                        ZStack {
                            Circle()
                                .fill(lineColor)
                                .frame(width: (isSelected ? selectedDotRadius : dotRadius) * 2,
                                       height: (isSelected ? selectedDotRadius : dotRadius) * 2)
                            
                            // bigger hit area
                            Circle()
                                .fill(Color.clear)
                                .contentShape(Circle())
                                .frame(width: 34, height: 34)
                                .onTapGesture {
                                    withAnimation(.easeOut(duration: 0.15)) {
                                        selectedIndex = index
                                    }
                                }
                        }
                        .position(x: x, y: y)
                    }
                }

                // CALLOUT / OVERVIEW
                if let idx = selectedIndex, points.indices.contains(idx) {
                    let x = xPosition(index: idx, count: points.count, width: size.width)
                    let y = yPosition(value: values[idx], minValue: minValue, range: range, height: size.height)

                    ChartCalloutView(point: points[idx])
                        .fixedSize()
                        .position(
                            x: clamp(x, min: 70, max: size.width - 70),
                            y: max(y - 40, 20)
                        )
                        .transition(.opacity.combined(with: .scale))
                }
            }
            .gesture(
                showDots
                ? DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        let idx = nearestIndex(
                            x: value.location.x,
                            width: size.width,
                            count: points.count
                        )
                        selectedIndex = idx
                    }
                    .onEnded { _ in
                        selectedIndex = nil
                    }
                : nil
            )
            .simultaneousGesture(
                showDots
                ? TapGesture().onEnded { selectedIndex = nil }
                : nil
            )
        }
        .frame(maxWidth: maxWidth, minHeight: minHeight)
    }

    // MARK: - Helpers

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

    private func nearestIndex(x: CGFloat, width: CGFloat, count: Int) -> Int {
        guard count > 1 else { return 0 }
        let step = width / CGFloat(count - 1)
        let idx = Int(round(x / step))
        return min(max(idx, 0), count - 1)
    }

    private func clamp(_ value: CGFloat, min: CGFloat, max: CGFloat) -> CGFloat {
        Swift.max(min, Swift.min(max, value))
    }
}

private struct ChartCalloutView: View {
    let point: BalanceChartPoint

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(point.formattedDate)
                .font(.caption)
                .foregroundStyle(.secondary)

            Text(point.formattedValue)
                .font(.subheadline.weight(.semibold))
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(Color.white.opacity(0.08))
        .cornerRadius(15)
        .overlay {
            RoundedRectangle(cornerRadius: 15)
                .stroke(Color.primaryGreenBorder, lineWidth: 1)
        }
    }
}
