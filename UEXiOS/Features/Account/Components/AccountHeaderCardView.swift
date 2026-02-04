//
//  AccountComponents.swift
//  UEXiOS
//
//  Created by Maks Paidych on 2026-01-30.
//

import SwiftUI
import _PhotosUI_SwiftUI

struct AccountHeaderCardView: View {
    @ObservedObject var viewModel: AccountFlowViewModel
    let name: String
    let accountId: String
    let onTap: () -> Void
    var onCopyAddress: (() -> Void)? = nil

    private var profileImageUrl: String? {
        viewModel.profilePictureUrl
    }

    var body: some View {
        VStack {
            Button(action: onTap) {
                HStack(spacing: 12) {
                    let avatarSize: CGFloat = 68
                    AccountAvatarCircleView(
                        imageUrl: profileImageUrl.flatMap(URL.init(string:)),
                        size: avatarSize
                    )

                    VStack(alignment: .leading, spacing: 10) {
                        Text(name)
                            .customFont(font: .robotoBold, size: .headline)
                            .foregroundStyle(.primaryText)

                        HStack(spacing: 10) {
                            Text(accountId)
                                .customFont(font: .robotoRegular, size: .body)
                                .foregroundStyle(.secondaryText)

                            Button {
                                onCopyAddress?()
                            } label: {
                                Image(.copyIc)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 20, height: 20)
                                    .foregroundStyle(.primaryGrayIcons)
                            }
                        }
                    }

                    Spacer()
                    Image(.arrowForwardIc)
                        .renderingMode(.template)
                        .foregroundStyle(.primaryText)
                }
                .padding(15)
                .background(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color(hex: "00FFAE").opacity(0.09),
                            Color.primaryBlue.opacity(0.09)
                        ]),
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .clipShape(RoundedRectangle(cornerRadius: 15))
                .overlay {
                    RoundedRectangle(cornerRadius: 15)
                        .stroke(Color.primaryGreenBorder, lineWidth: 1)
                }
            }
            .buttonStyle(.plain)
        }
    }

    @ViewBuilder
    private func defaultImage(size: CGFloat = 71) -> some View {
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

    // Avatar editing is handled in `EditAvatarView`.
}

