//
//  SideMenuRowType.swift
//  UEXiOS
//
//  Created by Maks Paidych on 01.12.2025.
//

import SwiftUI

enum SideMenuRowType: CaseIterable {
    case dashboard
    case transactions
    case sendCrypto
    case receiveCrypto
    case exchange
    case logout
    
    var title: String{
        switch self {
        case .dashboard:
            return "Dashboard"
        case .transactions:
            return "Transactions"
        case .sendCrypto:
            return "Send Crypto"
        case .receiveCrypto:
            return "Receive Crypto"
        case .exchange:
            return "Exchange"
        case .logout:
            return "Logout"
        }
    }
    
    var icon: Image {
        switch self {
        case .dashboard:
            return Image(.dashboardIc)
        case .transactions:
            return Image(.transactionIc)
        case .sendCrypto:
            return Image(.sendCryptoIc)
        case .receiveCrypto:
            return Image(.receiveCryptoIc)
        case .exchange:
            return Image(.exchangeIc)
        case .logout:
            return Image(.signOutIc)
        }
    }
    
//    var homeIcon: Image {
//        switch self {
//        case .transactions:
//            return Image(.transactionCalculator)
//        case .depositMoney:
//            return Image(.depositMoney)
//        case .sendMoney:
//            return Image(.sendMoney)
//        case .requestMoney:
//            return Image(.requestMoney)
//        case .exchangeMoney:
//            return Image(.exchange)
//        case .withdrawal:
//            return Image(.withdraw)
//        default:
//            return Image(.logoIc)
//        }
//    }
}
