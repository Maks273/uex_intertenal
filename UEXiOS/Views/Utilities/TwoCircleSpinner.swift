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

    @State private var rotation: Double = 0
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
                .rotationEffect(.degrees(rotation))
                .animation(
                    reduceMotion
                        ? .none
                        : .linear(duration: rotationDuration).repeatForever(autoreverses: false),
                    value: rotation
                )
        }
        .frame(width: size, height: size)
        .onAppear {
            guard !reduceMotion else { return }
            rotation = 360
        }
        .onDisappear { rotation = 0 }
    }
}

/// Standard loader used inside `.buttonStyle(.primary)` buttons.
/// Keeps consistent sizing and contrast on the primary gradient background.
struct PrimaryButtonSpinner: View {
    var body: some View {
        TwoCircleSpinner(
            size: 18,
            lineWidth: 2,
            bgColor: .white.opacity(0.2),
            highlightColor: .white
        )
    }
}

#Preview {
    TwoCircleSpinner(
        size: 48,
        lineWidth: 8,
        bgColor: .gray.opacity(0.3),
        highlightColor: .blue
    )
}
