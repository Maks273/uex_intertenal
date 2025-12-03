//
//  DashboardView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 27.11.2025.
//

import SwiftUI

struct DashboardView: View {
    @StateObject private var viewModel: DashboardViewModel
    
    init(viewModel: DashboardViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }
    
    var body: some View {
        PaddedScrollView(verticalPadding: 15, horizontalPadding: 15) {
            VStack(alignment: .center, spacing: 35) {
                VStack(alignment: .leading, spacing: 20) {
                    HStack(alignment: .center, spacing: 10) {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Total Balance")
                                .customFont(font: .robotoBold, size: .headline)
                                .foregroundStyle(.primaryText)
                            
                            Text("$23,540.00")
                                .customFont(font: .robotoBold, size: .title2)
                                .foregroundStyle(.primaryText)
                            
                            Text("Locked Balance $300")
                                .customFont()
                                .foregroundStyle(.tertiaryText)
                        }
                        
                        VStack(alignment: .leading, spacing: 10) {
                            Button {
                                
                            } label: {
                                Image(.eyeClosedIc)
                            }
                            
                            Spacer()
                            
                            Button {
                                
                            } label: {
                                Image(.questionIc)
                            }
                        }
                        
                        Spacer()
                        
                        Image(.chartMockIc)
                    }
                    
                    HStack(alignment: .center, spacing: 10) {
                        Button {
                            
                        } label: {
                            VStack(alignment: .center, spacing: 5) {
                                Image(.depositCashIc)
                                    .renderingMode(.template)
                                
                                Text("Deposit Cash")
                                    .customFont(font: .robotoBold, size: .body)
                            }
                            .frame(maxWidth: .infinity, alignment: .center)
                            .foregroundStyle(.primaryText)
                            .padding(.all, 10)
                            .background(.white.opacity(0.1))
                            .clipShape(RoundedRectangle(cornerRadius: 15))
                        }
                        
                        Button {
                            
                        } label: {
                            VStack(alignment: .center, spacing: 13) {
                                Image(.withdrawDashboardIc)
                                    .renderingMode(.template)
                                
                                Text("Withdraw Cash")
                                    .customFont(font: .robotoBold, size: .callout)
                            }
                            .frame(maxWidth: .infinity, alignment: .center)
                            .foregroundStyle(.primaryText)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 10)
                            .background(.white.opacity(0.1))
                            .clipShape(RoundedRectangle(cornerRadius: 15))
                        }
                        
                        Button {
                            
                        } label: {
                            VStack(alignment: .center, spacing: 5) {
                                Image(.sendDashboardIc)
                                    .renderingMode(.template)
                                
                                Text("Send")
                                    .customFont(font: .robotoBold, size: .body)
                            }
                            .frame(maxWidth: .infinity, alignment: .center)
                            .foregroundStyle(.primaryText)
                            .padding(.all, 10)
                            .background(.white.opacity(0.1))
                            .clipShape(RoundedRectangle(cornerRadius: 15))
                        }
                    }
                    .frame(height: 80)
                }
                .padding(.horizontal, 10)
                
                CreateExchangeOrderView(viewModel: CreateExchangeOrderViewModel(api: viewModel.api))
            }
        }
    }
}

#Preview {
    DashboardView(viewModel: DashboardViewModel(api: MockApiManager()))
}
