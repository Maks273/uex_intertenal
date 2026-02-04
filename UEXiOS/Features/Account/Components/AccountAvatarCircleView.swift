//
//  AccountAvatarCircleView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 2026-02-04.
//

import SwiftUI

struct AccountAvatarCircleView: View {
    let imageUrl: URL?
    var size: CGFloat
    var borderWidth: CGFloat = 2

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.primaryGreen.opacity(0.6), lineWidth: borderWidth)
                .frame(width: size + 3, height: size + 3)

            if let imageUrl {
                RemoteImageView(imageUrl: imageUrl, useWebSVG: true)
                    .frame(width: size, height: size)
                    .clipShape(Circle())
            } else {
                ZStack {
                    Circle()
                        .fill(Color.white.opacity(0.08))
                    Image(.personIc)
                        .resizable()
                        .scaledToFit()
                        .frame(width: size * 0.5, height: size * 0.5)
                        .foregroundStyle(.primaryText)
                }
                .frame(width: size, height: size)
                .clipShape(Circle())
            }
        }
    }
}

#Preview {
    VStack(spacing: 24) {
        AccountAvatarCircleView(imageUrl: nil, size: 90)
        AccountAvatarCircleView(imageUrl: URL(string: "https://api.stage-copr-qtech.site/uploads/user-profile/thumb/Screenshot2026-02-03at111659.webp"), size: 90)
    }
    .padding()
    .background(Color.primaryBackground)
}

