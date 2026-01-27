//
//  SuccessCompleteView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 22.01.2026.
//

import SwiftUI

struct SuccessCompleteView<PrimaryInfo: View, SecondaryInfo: View, LeftButton: View, RightButton: View>: View {
    let title: String
    let message: String
    let primaryInfo: PrimaryInfo
    let secondaryInfo: SecondaryInfo
    let leftButton: LeftButton
    let rightButton: RightButton
    
    init(
        title: String,
        message: String,
        @ViewBuilder primaryInfo: () -> PrimaryInfo,
        @ViewBuilder secondaryInfo: () -> SecondaryInfo,
        @ViewBuilder leftButton: () -> LeftButton,
        @ViewBuilder rightButton: () -> RightButton
    ) {
        self.title = title
        self.message = message
        self.primaryInfo = primaryInfo()
        self.secondaryInfo = secondaryInfo()
        self.leftButton = leftButton()
        self.rightButton = rightButton()
    }
    
    var body: some View {
        VStack(alignment: .center, spacing: 30) {
            HStack(alignment: .center, spacing: 16) {
                Spacer()
                
                Image(.successIc)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 70, height: 65)
                
                VStack(alignment: .leading, spacing: 10) {
                    Text(title)
                        .customFont(font: .robotoBold, size: .title2)
                        .foregroundStyle(.primaryText)
                    
                    Text(message)
                        .customFont(font: .robotoRegular, size: .body)
                        .foregroundStyle(.primaryText)
                }
                .frame(maxWidth: .infinity, alignment: .center)
                
                Spacer()
            }
            .padding(.horizontal, 32)
            .frame(maxWidth: .infinity, alignment: .center)
            
            primaryInfo
            secondaryInfo
            
            HStack(spacing: 10) {
                leftButton
                rightButton
            }
            .padding(.top, 14)
        }
        .padding(.top, 10)
    }
}

