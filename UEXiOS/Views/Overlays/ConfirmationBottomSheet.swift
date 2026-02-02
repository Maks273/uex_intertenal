//
//  ConfirmationBottomSheet.swift
//  UEXiOS
//
//  Created by Maks Paidych on 2026-01-28.
//

import SwiftUI

struct ConfirmationBottomSheet: View {
    let title: String
    let message: String
    let primaryTitle: String
    let secondaryTitle: String
    let isPrimaryDisabled: Bool
    let onPrimary: () -> Void
    let onSecondary: () -> Void
    let onTapOutside: () -> Void

    var body: some View {
        let screenBounds = UIScreen.main.bounds
        GeometryReader { geometry in
            ZStack {
                VisualEffectView(effect: UIBlurEffect(style: .systemUltraThinMaterial))
                    .frame(width: max(geometry.size.width, screenBounds.width),
                           height: max(geometry.size.height, screenBounds.height))
                    .position(x: screenBounds.midX, y: screenBounds.midY)
                    .overlay(Color.black.opacity(0.35))
                    .onTapGesture {
                        onTapOutside()
                    }

                VStack {
                    Spacer()

                    VStack(spacing: 20) {
                        Text(title)
                            .customFont(font: .robotoBold, size: .title2)
                            .foregroundStyle(.primaryText)

                        Text(message)
                            .customFont(font: .robotoRegular, size: .body)
                            .foregroundStyle(.primaryText)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 6)

                        HStack(spacing: 12) {
                            SecondaryActionButton(title: secondaryTitle) {
                                onSecondary()
                            }
                            .frame(height: 44)

                            PrimaryActionButton(title: primaryTitle, isDisabled: isPrimaryDisabled) {
                                onPrimary()
                            }
                            .frame(height: 44)
                        }
                        .padding(.top, 30)
                        .padding(.bottom, 40)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 30)
                    .frame(maxWidth: .infinity)
                    .background(Color.primaryBackground)
                    .clipShape(RoundedCorner(radius: 25, corners: [.topLeft, .topRight]))
                }
            }
            .frame(width: max(geometry.size.width, screenBounds.width),
                   height: max(geometry.size.height, screenBounds.height))
        }
        .ignoresSafeArea()
    }
}


#Preview {
    ConfirmationBottomSheet(
        title: "Log out",
        message: "Are you sure you want to log out of your account?",
        primaryTitle: "Log out",
        secondaryTitle: "Cancel",
        isPrimaryDisabled: false,
        onPrimary: {
           
        },
        onSecondary: {
            
        },
        onTapOutside: {
            
        }
    )
}
