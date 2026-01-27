//
//  SecondaryActionButton.swift
//  UEXiOS
//
//  Created by Maks Paidych on 26.01.2026.
//

import SwiftUI

struct SecondaryActionButton: View {
    let title: String
    var isDisabled: Bool = false
    let action: () -> Void
    
    var body: some View {
        Button {
            action()
        } label: {
            Text(title)
                .customFont(font: .robotoBold, size: .headline)
                .foregroundStyle(.primaryText)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 15)
        }
        .background(Color.white.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 50))
        .overlay(
            RoundedRectangle(cornerRadius: 50)
                .stroke(Color.white.opacity(0.16), lineWidth: DesignSystem.Border.thin)
        )
        .disabled(isDisabled)
        .allowsHitTesting(!isDisabled)
    }
}


