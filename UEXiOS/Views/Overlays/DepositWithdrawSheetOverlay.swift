//
//  DepositWithdrawSheetOverlay.swift
//  UEXiOS
//
//  Created by Maks Paidych on 15.01.2026.
//

import SwiftUI

enum DashboardActionSheetItem {
    case deposit
    case withdraw
    case photoSource
    
    var actions: [(title: String, icon: Image, route: DashboardActionRoute)] {
        switch self {
        case .deposit:
            return [
                ("Deposit Cash", Image(.withdrawDashboardIc), .depositCash),
                ("Receive Crypto", Image(.receiveCryptoIc), .receiveCrypto)
                //("Exchange", Image(.exchangeIc), .exchange)
            ]
        case .withdraw:
            return [
                ("Withdraw Cash", Image(.withdrawDashboardIc), .withdrawCash),
                ("Send Crypto", Image(.sendCryptoIc), .sendCrypto),
            ]
        case .photoSource:
            return [
                ("Upload from gallery", Image(systemName: "photo.on.rectangle"), .photoLibrary),
                ("Camera", Image(systemName: "camera"), .camera)
            ]
        }
    }
    
    var title: String {
        switch self {
        case .deposit: return "Deposit"
        case .withdraw: return "Withdraw"
        case .photoSource: return "Select Photo"
        }
    }
}

enum DashboardActionRoute {
    case depositCash
    case withdrawCash
    case sendCrypto
    case receiveCrypto
    case exchange
    case photoLibrary
    case camera
}

struct DepositWithdrawSheetOverlay: View {
    @Binding var activeActionSheet: DashboardActionSheetItem?
    var onSelect: ((DashboardActionRoute) -> Void)?
    
    var body: some View {
        if let sheet = activeActionSheet {
            ZStack(alignment: .bottom) {
                Color.black.opacity(0.2)
                    .ignoresSafeArea()
                    .onTapGesture {
                        dismiss()
                    }
                
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(Array(sheet.actions.enumerated()), id: \.offset) { index, item in
                        Button {
                            onSelect?(item.route)
                            dismiss()
                        } label: {
                            HStack(spacing: 12) {
                                item.icon
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 20, height: 20)
                                    .foregroundStyle(.primaryText)
                                
                                Text(item.title)
                                    .customFont(font: .robotoRegular, size: .headline)
                                    .foregroundStyle(.primaryText)
                                
                                Spacer()
                                
                                Image(.arrowForwardIc)
                                    .renderingMode(.template)
                                    .foregroundStyle(.primaryText)
                            }
                            .padding(.vertical, 14)
                            .padding(.horizontal, 20)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        
                        if index < sheet.actions.count - 1 {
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
            .animation(.easeInOut, value: activeActionSheet)
        }
    }
    
    private func dismiss() {
        withAnimation(.easeInOut) {
            activeActionSheet = nil
        }
    }
}
