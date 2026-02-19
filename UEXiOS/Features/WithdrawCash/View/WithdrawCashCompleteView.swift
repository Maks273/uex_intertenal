//
//  WithdrawCashCompleteView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 23.01.2026.
//

import SwiftUI

struct WithdrawCashCompleteView: View {
    @EnvironmentObject var router: Router
    @ObservedObject var viewModel: WithdrawCashViewModel
    
    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .top) {
                Image(.background2Ic)
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
                
                VStack(spacing: 16) {
                    UexNavigationView(title: "Withdraw Complete") {
                        router.popToRoot()
                    }
                    .padding(.horizontal, 23)
                    
                    PaddedScrollView(verticalPadding: 0, horizontalPadding: 20) {
                        SuccessCompleteView(
                            title: "SUCCESS!",
                            message: "Money has been successfully withdrawed",
                            primaryInfo: {
                                HStack(spacing: 8) {
                                    Text("Withdrawed Amount")
                                        .customFont(font: .robotoBold, size: .body)
                                        .foregroundStyle(.primaryGreen)
                                    
                                    Spacer()
                                    
                                    Text(viewModel.totalText)
                                        .customFont(font: .robotoBold, size: .body)
                                        .foregroundStyle(.primaryGreen)
                                }
                                .padding(.vertical, 15)
                                .padding(.horizontal, 14)
                                .frame(maxWidth: .infinity)
                                .background(Color.primaryGreen.opacity(0.1))
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                            },
                            secondaryInfo: {
                                EmptyView()
                            },
                            leftButton: { },
                            rightButton: {
                                PrimaryActionButton(title: "Withdraw again") {
                                    viewModel.resetForNewWithdrawal()
                                    router.pop(count: 2)
                                }
                            }
                        )
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.top, 10)
                    }
                }
                .frame(height: geometry.size.height, alignment: .top)
            }
            .ignoresSafeArea(.keyboard, edges: .bottom)
        }
        .navigationBarHidden(true)
    }
}


