//
//  DepositWithdrawSheetOverlay.swift
//  UEXiOS
//
//  Created by Maks Paidych on 15.01.2026.
//

import SwiftUI

//MARK: DepositWithdrawAction Model
struct DepositWithdrawAction: Identifiable {
    let id = UUID()
    let title: String
    let icon: Image
    let onTap: (() -> Void)?
}


//MARK: DepositWithdrawSheetOverlay
struct DepositWithdrawSheetOverlay: View {
    @Binding var activeActionSheet: DepositWithdrawActionSheet?
    @Binding var currentScreen: SideMenuRowType
    
    var body: some View {
        if let sheet = activeActionSheet {
            ZStack(alignment: .bottom) {
                Color.black.opacity(0.2)
                    .ignoresSafeArea()
                    .onTapGesture {
                        withAnimation(.easeInOut) {
                            activeActionSheet = nil
                        }
                    }
                
                let actions = sheet.actions(navigate: { route in
                    currentScreen = route
                })
                
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(Array(actions.enumerated()), id: \.element.id) { index, action in
                        sheetRow(title: action.title, icon: action.icon) {
                            withAnimation(.easeInOut) {
                                activeActionSheet = nil
                            }
                            action.onTap?()
                        }
                        
                        if index < actions.count - 1 {
                            Divider()
                                .background(Color.white.opacity(0.12))
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .frame(height: UIScreen.main.bounds.height * 0.3, alignment: .top)
                .padding(.top, 20)
                .ignoresSafeArea(edges: .bottom)
                .background(
                    ZStack {
                        VisualEffectView(effect: UIBlurEffect(style: .systemUltraThinMaterialDark))
                        Color.primaryBackground
                    }
                )
                .cornerRadius(26, corners: [.topLeft, .topRight])
                .transition(.move(edge: .bottom))
            }
        }
    }
    
    private func sheetRow(title: String, icon: Image, action: @escaping () -> Void) -> some View {
        Button {
            action()
        } label: {
            HStack(spacing: 12) {
                icon
                    .resizable()
                    .scaledToFit()
                    .frame(width: 20, height: 20)
                    .foregroundStyle(.primaryText)
                
                Text(title)
                    .customFont(font: .robotoRegular, sizeValue: 16)
                    .foregroundStyle(.primaryText)
                
                Spacer()
                
                Image(.arrowForwardIc)
                    .renderingMode(.template)
                    .foregroundStyle(.primaryText)
            }
            .padding(.vertical, 14)
            .padding(.horizontal, 20)
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(PlainButtonStyle())
    }
}

//MARK: enum DepositWithdrawActionSheet
enum DepositWithdrawActionSheet {
    case deposit
    case withdraw
    
    var title: String {
        switch self {
        case .deposit:
            return "Deposit"
        case .withdraw:
            return "Withdraw"
        }
    }
    
    func actions(navigate: @escaping (SideMenuRowType) -> Void) -> [DepositWithdrawAction] {
        switch self {
        case .deposit:
            return [
                DepositWithdrawAction(title: "Deposit Cash", icon: Image(.withdrawDashboardIc)) {
                    navigate(.transactions)
                },
                DepositWithdrawAction(title: "Send Crypto", icon: Image(.sendCryptoIc)) {
                    navigate(.sendCrypto)
                },
                DepositWithdrawAction(title: "Exchange", icon: Image(.exchangeIc)) {
                    navigate(.exchange)
                }
            ]
        case .withdraw:
            return [
                DepositWithdrawAction(title: "Withdraw Cash", icon: Image(.withdrawDashboardIc)) {
                    navigate(.sendCrypto)
                },
                DepositWithdrawAction(title: "Receive Crypto", icon: Image(.receiveCryptoIc)) {
                    navigate(.receiveCrypto)
                }
            ]
        }
    }
}
