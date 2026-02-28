//
//  TotalBalanceHeaderView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 16.01.2026.
//

import SwiftUI


struct TotalBalanceHeaderView<ChartContent: View>: View {
    let title: String
    let amountText: String
    let onHoldText: String
    let chartContent: ChartContent
    let isExpanded: Bool
    let isBalanceHidden: Bool
    let onToggleBalance: () -> Void
    let onExpand: () -> Void
    let onHoldTap: () -> Void
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 6) {
                    Text(title)
                        .customFont(font: .robotoBold, size: .headline)
                        .foregroundStyle(.primaryText)
                    
                    Spacer()
                    
                    Button {
                        onToggleBalance()
                    } label: {
                        Image(isBalanceHidden ? .eyeIc : .eyeClosedIc)
                    }
                    .buttonStyle(PlainButtonStyle())
                    
                    Spacer()
                    
                    if !isExpanded {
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
                        .customFont(font: .robotoBold, size: .titleXL)
                        .foregroundStyle(.primaryText)
                    
                    Spacer()
                    
                    if !isExpanded {
                        chartContent
                    }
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
