//
//  TotalBalanceHeaderView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 16.01.2026.
//

import SwiftUI


struct TotalBalanceHeaderView: View {
    let title: String
    let amountText: String
    let onHoldText: String
    let chartImage: Image
    let onTitleTap: () -> Void
    let onToggleBalance: () -> Void
    let onExpand: () -> Void
    let onHoldTap: () -> Void
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 6) {
                    Button {
                        onTitleTap()
                    } label: {
                        HStack(spacing: 6) {
                            Text(title)
                                .customFont(font: .robotoBold, size: .headline)
                                .foregroundStyle(.primaryText)
                            
                            Image(.dropdownDownArrowIc)
                                .renderingMode(.template)
                                .foregroundStyle(.primaryText)
                        }
                    }
                    .buttonStyle(PlainButtonStyle())
                    
                    Spacer()
                    
                    HStack(spacing: 12) {
                        Spacer()
                        
                        Button {
                            onToggleBalance()
                        } label: {
                            Image(.eyeClosedIc)
                        }
                        
                        Spacer()
                        
                        Button {
                            onExpand()
                        } label: {
                            Image(.enlarge)
                        }
                        .foregroundStyle(.primaryText)
                    }
                }
                
                HStack {
                    Text(amountText)
                        .customFont(font: .robotoBold, size: .title2)
                        .foregroundStyle(.primaryText)
                    Spacer()
                    
                    chartImage
                        .resizable()
                        .frame(width: 64, height: 46)
                }
                
                Button {
                    onHoldTap()
                } label: {
                    HStack(spacing: 6) {
                        Text(onHoldText)
                            .customFont()
                            .foregroundStyle(.tertiaryText)
                            .lineLimit(1)
                            .minimumScaleFactor(0.9)
                        
                        Image(.arrowForwardIc)
                            .renderingMode(.template)
                            .foregroundStyle(.tertiaryText)
                    }
                }
                .buttonStyle(PlainButtonStyle())
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
