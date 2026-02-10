//
//  FullScreenLoaderView.swift
//  UEXiOS
//

import SwiftUI

/// Full-screen loader shown after login while transitioning to main app (token commit + initial data).
struct FullScreenLoaderView: View {
    @EnvironmentObject private var windowManager: WindowManager

    private let transitionDelay: UInt64 = 350_000_000 // 0.35s

    var body: some View {
        Image(.backgraundIc)
            .resizable()
            .ignoresSafeArea()
            .overlay {
                HStack(spacing: 16) {
                    TwoCircleSpinner(
                        size: 48,
                        lineWidth: 6,
                        bgColor: Color.white.opacity(0.2),
                        highlightColor: Color.primaryBlue
                    )
                    Text("Loading")
                        .customFont(font: .robotoMedium, size: .title3)
                        .foregroundStyle(.white)
                }
            }
            .task {
                try? await Task.sleep(nanoseconds: transitionDelay)
                await MainActor.run {
                    windowManager.currentWindow = .main
                }
            }
    }
}

#Preview {
    FullScreenLoaderView()
        .environmentObject(WindowManager())
}
