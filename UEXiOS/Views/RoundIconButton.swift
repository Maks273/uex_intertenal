//
//  RoundIconButton.swift
//  UEXiOS
//
//  Created by Maks Paidych on 19.01.2026.
//

import SwiftUI

struct RoundIconButton: View {
    let image: Image
    let imageSize: CGSize
    let action: () -> Void
    var foregroundStyle: AnyShapeStyle = AnyShapeStyle(Color.primaryGrayIcons)
    var renderingMode: Image.TemplateRenderingMode = .template
    var backgroundColor: Color = Color.white.opacity(0.1)
    var size: CGFloat = 45
    
    var body: some View {
        Button {
            action()
        } label: {
            image
                .renderingMode(renderingMode)
                .resizable()
                .scaledToFill()
                .frame(width: imageSize.width, height: imageSize.height)
                .foregroundStyle(foregroundStyle)
                .frame(width: size, height: size)
                .background(backgroundColor)
                .clipShape(Circle())
        }
    }
}

