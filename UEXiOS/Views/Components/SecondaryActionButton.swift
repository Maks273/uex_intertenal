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
    var showsBorder: Bool = true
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
        .overlay {
            if showsBorder {
                RoundedRectangle(cornerRadius: 50)
                    .stroke(.primaryGrayBorder, lineWidth: DesignSystem.Border.thin)
            }
        }
        .disabled(isDisabled)
        .allowsHitTesting(!isDisabled)
    }
}

#Preview {
    SecondaryActionButton(title: "Cancel", isDisabled: true, showsBorder: true, action: {})
}


