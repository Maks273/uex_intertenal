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
    let sizeValue: Int?
    
    func body(content: Content) -> some View {
        let resolvedSize = sizeValue.map { CGFloat($0) } ?? size.rawValue
        return content
            .font(Font.custom(font.rawValue, size: resolvedSize))
    }
}
