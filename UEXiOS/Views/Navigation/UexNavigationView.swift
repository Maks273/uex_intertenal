//
//  UexNavigationView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 20.01.2026.
//

import SwiftUI

struct UexNavigationView: View {
    let title: String
    let onAction: () -> Void
    
    var body: some View {
        HStack {
            Button {
                onAction()
            } label: {
                Image(.backSmallIc)
                    .renderingMode(.template)
                    .foregroundStyle(.primaryGrayIcons)
                    .padding(.vertical, 16.5)
                    .padding(.horizontal, 19.5)
                    .background(Color.white.opacity(0.1))
                    .clipShape(Circle())
            }
            
            Spacer()
            
            Text(title)
                .customFont(font: .robotoBold, size: .title2)
                .foregroundStyle(.primaryText)
            
            Spacer()
            
            Color.clear
                .frame(width: 36, height: 36)
        }
        //.padding(.horizontal, 23)
    }
}
