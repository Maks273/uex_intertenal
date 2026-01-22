//
//  FilterPillButton.swift
//  UEXiOS
//
//  Created by Maks Paidych on 21.01.2026.
//

import SwiftUI


struct FilterPillButton: View {
    let title: String
    let onTap: () -> Void
    
    var body: some View {
        Button {
            onTap()
        } label: {
            HStack {
                Text(title)
                    .customFont(font: .robotoRegular, size: .footnote)
                    .foregroundStyle(.primaryText)
                    .lineLimit(1)
                
                Spacer()
                
                Image(.dropdownDownArrowIc)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 12, height: 14)
                    .foregroundStyle(.primaryText)
                    .scaleEffect(1.5)
            }
            .frame(maxWidth: .infinity, minHeight: 15)
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .background(.white.opacity(0.08))
            .cornerRadius(35)
        }
        .buttonStyle(PlainButtonStyle())
    }
}
