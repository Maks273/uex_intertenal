//
//  AccountComponents.swift
//  UEXiOS
//
//  Created by Maks Paidych on 2026-01-30.
//

import SwiftUI

struct AccountHeaderCardView: View {
    let name: String
    let accountId: String
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .stroke(Color.primaryGreen.opacity(0.6), lineWidth: 2)
                        .frame(width: 71, height: 71)
                    Image(.personIc)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 37.5, height: 37.5)
                        .foregroundStyle(.primaryText)
                }

                VStack(alignment: .leading, spacing: 10) {
                    Text(name)
                        .customFont(font: .robotoBold, size: .headline)
                        .foregroundStyle(.primaryText)
                    
                    HStack(spacing: 10) {
                        Text(accountId)
                            .customFont(font: .robotoRegular, size: .body)
                            .foregroundStyle(.secondaryText)
                        
                        Button {
                            //viewModel.copyAddress()
                        } label: {
                            Image(.copyIc)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 20, height: 20)
                                .foregroundStyle(.primaryGrayIcons)
                        }
                    }
                }

                Spacer()

                Image(.arrowForwardIc)
                    .renderingMode(.template)
                    .foregroundStyle(.primaryText)
            }
            .padding(.horizontal, 15)
            .padding(.vertical, 15)
            .background(Color.white.opacity(0.08))
            .clipShape(RoundedRectangle(cornerRadius: 15))
            .overlay {
                RoundedRectangle(cornerRadius: 15)
                    .stroke(Color.primaryGreenBorder.opacity(0.1), lineWidth: 1)
            }
        }
        .buttonStyle(.plain)
    }
}

#Preview("AccountHeaderCardView") {
    AccountHeaderCardView(name: "Alexandr Jonsonson", accountId: "ID 11234346636") {}
        .padding()
        .background(Color.primaryBackground)
}
