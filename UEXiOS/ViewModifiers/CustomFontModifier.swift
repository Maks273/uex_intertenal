//
//  CustomFontModifier.swift
//  UEXiOS
//
//  Created by Maks Paidych on 24.11.2025.
//

import SwiftUI

struct CustomFontModifier: ViewModifier {
    let font: FontName
    let size: FontSize
    
    func body(content: Content) -> some View {
        content
            .font(Font.custom(font.rawValue, size: size.rawValue))
    }
}
