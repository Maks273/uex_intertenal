//
//  KycStatus.swift
//  UEXiOS
//
//  Created by Maks Paidych on 2026-01-30.
//

import SwiftUI

enum KycStatus {
    case pending
    case verified
    case rejected

    var title: String {
        switch self {
        case .pending:
            return "Pending"
        case .verified:
            return "Verified"
        case .rejected:
            return "Rejected"
        }
    }

    var subtitle: String {
        switch self {
        case .pending:
            return "User identity update pending"
        case .verified:
            return "User identity updated successfully"
        case .rejected:
            return "User identity update rejected"
        }
    }

    var icon: UIImage {
        switch self {
        case .pending:
            return .pendingIc
        case .verified:
            return .verifiedIc
        case .rejected:
            return .cancelledIc
        }
    }

    var iconColor: Color {
        switch self {
        case .pending:
            return .primaryBlue
        case .verified:
            return .primaryGreen
        case .rejected:
            return .primaryRed
        }
    }
}
