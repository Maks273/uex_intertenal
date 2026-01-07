//
//  ButtonStyleViewModifiers.swift
//  UEXiOS
//
//  Created by Maks Paidych on 24.11.2025.
//

import SwiftUI

struct PrimaryButton: ViewModifier {
    var isDisabled: Bool = false
    
    func body(content: Content) -> some View {
        content
            .frame(maxWidth: .infinity)
            .customFont(font: .robotoBold, size: .title2)
            .foregroundStyle(.primaryButtonText)
            .padding(.vertical, 10)
            .background(
                Group {
                    if isDisabled {
                        Color.gray.opacity(0.5)
                    } else {
                        LinearGradient(
                            stops: [
                                Gradient.Stop(color: Color(red: 0, green: 1, blue: 0.68), location: 0.00),
                                Gradient.Stop(color: Color(red: 0, green: 0.4, blue: 0.87), location: 1.00),
                            ],
                            startPoint: UnitPoint(x: 0, y: 0.5),
                            endPoint: UnitPoint(x: 1, y: 0.5)
                        )
                    }
                }
            )
            .clipShape(RoundedRectangle(cornerRadius: 35))
    }
}

struct SecondaryButton: ViewModifier {
    let fontSize: FontSize
    
    func body(content: Content) -> some View {
        content
            .customFont(font: .robotoRegular, size: fontSize)
            .foregroundStyle(.secondaryButtonText)
            .background(.clear)
    }
}
