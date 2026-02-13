//
//  CompleteAccountSetupCardView.swift
//  UEXiOS
//
//

import SwiftUI

private enum Layout {
    static let cardPaddingH: CGFloat = 16
    static let cardPaddingV: CGFloat = 15
    static let cardCornerRadius: CGFloat = 16
    static let contentSpacing: CGFloat = 12
    static let iconCircleSize: CGFloat = 25
    static let iconSize: CGFloat = 14
    static let progressPillWidth: CGFloat = 33
    static let progressPillHeight: CGFloat = 24
    static let progressPillCornerRadius: CGFloat = 5
    static let verifiedCheckmarkCircleSize: CGFloat = 24
    static let verifiedCheckmarkIconSize: CGFloat = 14
}

struct CompleteAccountSetupCardView: View {
    let completedCount: Int
    let onTap: () -> Void

    private var isFullyVerified: Bool { completedCount == 3 }

    var body: some View {
        Button(action: onTap) {
            Group {
                if isFullyVerified {
                    fullyVerifiedContent
                } else {
                    setupInProgressContent
                }
            }
            .padding(.horizontal, Layout.cardPaddingH)
            .padding(.vertical, Layout.cardPaddingV)
            .background(Color.white.opacity(0.08))
            .clipShape(RoundedRectangle(cornerRadius: Layout.cardCornerRadius))
            .overlay {
                RoundedRectangle(cornerRadius: Layout.cardCornerRadius)
                    .stroke(Color.white.opacity(0.1), lineWidth: 1)
            }
        }
        .buttonStyle(.plain)
    }

    private var fullyVerifiedContent: some View {
        HStack(spacing: Layout.contentSpacing) {
            Spacer(minLength: 0)
            ZStack {
                Image(.verifiedIc)
                    .resizable()
            }
            .frame(width: Layout.verifiedCheckmarkCircleSize, height: Layout.verifiedCheckmarkCircleSize)

            Text("Fully verified")
                .customFont(font: .robotoBold, size: .headline)
                .foregroundStyle(.primaryText)

            Spacer(minLength: 0)
        }
    }

    private var setupInProgressContent: some View {
        HStack(spacing: Layout.contentSpacing) {
            ZStack {
                Circle()
                    .fill(Color.white)
                    .frame(width: Layout.iconCircleSize, height: Layout.iconCircleSize)
                Image(systemName: "exclamationmark")
                    .font(.system(size: Layout.iconSize, weight: .semibold))
                    .foregroundStyle(Color.black)
            }
            .frame(width: Layout.iconCircleSize, height: Layout.iconCircleSize)

            Text("Complete Account Setup")
                .customFont(font: .robotoBold, size: .headline)
                .foregroundStyle(.primaryText)

            Text("\(completedCount)/3")
                .customFont(font: .robotoRegular, size: .body)
                .foregroundStyle(.primary)
                .frame(width: Layout.progressPillWidth, height: Layout.progressPillHeight, alignment: .center)
                .background(Color.white.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: Layout.progressPillCornerRadius))

            Spacer(minLength: 0)

            Image(.arrowForwardIc)
                .renderingMode(.template)
                .foregroundStyle(.primaryText)
        }
    }
}

#Preview("CompleteAccountSetupCardView - 0/3") {
    CompleteAccountSetupCardView(completedCount: 0, onTap: {})
        .padding()
        .background(Color.primaryBackground)
}

#Preview("CompleteAccountSetupCardView - 2/3") {
    CompleteAccountSetupCardView(completedCount: 2, onTap: {})
        .padding()
        .background(Color.primaryBackground)
}

#Preview("CompleteAccountSetupCardView - Fully verified") {
    CompleteAccountSetupCardView(completedCount: 3, onTap: {})
        .padding()
        .background(Color.primaryBackground)
}


