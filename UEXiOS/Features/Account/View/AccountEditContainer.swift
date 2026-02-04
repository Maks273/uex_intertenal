//
//  AccountEditViews.swift
//  UEXiOS
//
//  Created by Maks Paidych on 2026-01-30.
//

import SwiftUI

struct AccountEditContainer<Content: View>: View {
    let title: String
    let subtitle: String
    let onBack: () -> Void
    let onCancel: () -> Void
    let onSave: () -> Void
    let content: Content

    init(
        title: String,
        subtitle: String,
        onBack: @escaping () -> Void,
        onCancel: @escaping () -> Void,
        onSave: @escaping () -> Void,
        @ViewBuilder content: () -> Content
    ) {
        self.title = title
        self.subtitle = subtitle
        self.onBack = onBack
        self.onCancel = onCancel
        self.onSave = onSave
        self.content = content()
    }

    var body: some View {
        ZStack(alignment: .top) {
            Image(.background2Ic)
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()

            PaddedScrollView(ignoresSafeArea: false,verticalPadding: 0, horizontalPadding: 0) {
                VStack(alignment: .leading, spacing: 20) {
                    Button(action: onBack) {
                        Image(.backSmallIc)
                            .renderingMode(.template)
                            .foregroundStyle(.primaryGrayIcons)
                            .padding(.vertical, 16.5)
                            .padding(.horizontal, 19.5)
                            .background(Color.white.opacity(0.1))
                            .clipShape(Circle())
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text(title.uppercased())
                            .customFont(font: .robotoBold, size: .titleXL)
                            .foregroundStyle(.primaryText)
                            .kerning(1.1)

                        Text(subtitle)
                            .customFont(font: .robotoRegular, size: .body)
                            .foregroundStyle(.primaryText)
                    }

                    content

                    HStack(spacing: 12) {
                        SecondaryActionButton(title: "Cancel",showsBorder: false) {
                            onCancel()
                        }
                        .frame(height: 44)

                        PrimaryActionButton(title: "Save Changes") {
                            onSave()
                        }
                        .frame(height: 44)
                    }
                    .padding(.top, 20)

                    Spacer(minLength: 24)
                }
                .padding(.horizontal, 24)
                .padding(.top, 16)
            }
        }
        .navigationBarHidden(true)
        .toastable()
    }
}

#Preview {
    AccountEditContainer(title: "", subtitle: "", onBack: {}, onCancel: {}, onSave: {}, content: {})
}
