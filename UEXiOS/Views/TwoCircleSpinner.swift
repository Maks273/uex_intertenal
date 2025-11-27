//
//  TwoCircleSpinner.swift
//  UEXiOS
//
//  Created by Maks Paidych on 27.11.2025.
//

import SwiftUI

struct TwoCircleSpinner: View {
    var size: CGFloat = 24
    var lineWidth: CGFloat = 4
    var bgColor: Color = .black
    var highlightColor: Color = Color.white
    var arcLength: CGFloat = 0.12
    var rotationDuration: Double = 1.0

    @State private var isAnimating = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            // Background ring
            Circle()
                .trim(from: 0, to: 1)
                .stroke(bgColor, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .frame(width: size, height: size)

            // Small moving arc (line segment on the circle)
            Circle()
                .trim(from: 0, to: arcLength)
                .stroke(highlightColor, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .frame(width: size, height: size)
                .rotationEffect(.degrees(isAnimating ? 360 : 0))
                .animation(
                    reduceMotion
                        ? .none
                        : .linear(duration: rotationDuration).repeatForever(autoreverses: false),
                    value: isAnimating
                )
        }
        .frame(width: size, height: size)
        .onAppear { if !reduceMotion { isAnimating = true } }
        .onDisappear { isAnimating = false }
    }
}
