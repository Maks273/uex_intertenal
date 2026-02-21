//
//  PrimaryActionButton.swift
//  UEXiOS
//
//  Created by Maks Paidych on 26.01.2026.
//

import SwiftUI

struct PrimaryActionButton: View {
    let title: String
    var systemImageName: String? = nil
    var isDisabled: Bool = false
    var loadingState: LoadingState? = nil
    var verticalPaddingsForText: CGFloat? = 6
    let action: () -> Void

    private var isLoading: Bool {
        loadingState == .loading
    }

    var body: some View {
        Button {
            action()
        } label: {
            HStack(spacing: 15) {
                if isLoading {
                    TwoCircleSpinner(size: 20, lineWidth: 4, bgColor: Color.gray.opacity(0.3), highlightColor: Color.blue)
                }
                Text(title)
                    .customFont(font: .robotoBold, size: .headline)

                if !isLoading, let systemImageName {
                    Image(systemName: systemImageName)
                        .resizable()
                        .frame(width: 8, height: 12)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, verticalPaddingsForText)
        }
        .buttonStyle(.primary, isDisabled: isDisabled || isLoading)
        .disabled(isDisabled || isLoading)
        .allowsHitTesting(!isDisabled && !isLoading)
    }
}

struct PrimaryActionButton_Previews: PreviewProvider {
    static var previews: some View {
        VStack(spacing: 12) {
            PrimaryActionButton(title: "Review order") { }
            PrimaryActionButton(title: "+ Add") { }
            PrimaryActionButton(title: "Review order", systemImageName: "chevron.right") { }
            PrimaryActionButton(title: "Go to verification", isDisabled: true) { }
            PrimaryActionButton(title: "Loading...", loadingState: .loading) { }
        }
        .padding()
        .background(Color.primaryBackground)
    }
}

