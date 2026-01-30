//
//  AccountModels.swift
//  UEXiOS
//
//  Created by Maks Paidych on 2026-01-30.
//

import Foundation

enum KYCStatus {
    case verified
    case notPassed
}

struct AccountProfile {
    var fullName: String
    var accountId: String
    var email: String
    var kycStatus: KYCStatus
    var isTwoFactorEnabled: Bool
    var isFaceIdEnabled: Bool
}

struct AccountInformation {
    var firstName: String
    var lastName: String
    var phone: String
    var timeZone: String
    var country: String
    var state: String
    var city: String
    var address1: String
    var address2: String

    var fullName: String {
        "\(firstName) \(lastName)"
    }
}

extension AccountProfile {
    var maskedEmail: String {
        let parts = email.split(separator: "@")
        guard parts.count == 2 else { return email }
        let name = String(parts[0])
        let domain = String(parts[1])
        let prefix = name.prefix(2)
        return "\(prefix)***@\(domain)"
    }

    var kycTitle: String {
        kycStatus == .verified ? "KYC Verified" : "KYC Not Passed"
    }

    var isKycVerified: Bool {
        kycStatus == .verified
    }
}
