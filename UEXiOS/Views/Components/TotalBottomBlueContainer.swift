//
//  TotalBottomBlueContainer.swift
//  UEXiOS
//


import SwiftUI

struct BottomSummaryContainer: View {
    
    let title: String
    let value: String
    var foregroundColor: Color = .primaryLightBlue
    
    var body: some View {
        HStack {
            Text(title)
                .customFont(font: .robotoBold, size: .headline)
                .foregroundStyle(foregroundColor)
            
            Spacer()
            
            Text(value)
                .customFont(font: .robotoBold, size: .headline)
                .foregroundStyle(foregroundColor)
        }
        .padding(15)
        .background(Color.white.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 15))
    }
}

