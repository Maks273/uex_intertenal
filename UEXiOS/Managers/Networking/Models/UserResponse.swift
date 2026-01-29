//
//  UserResponse.swift
//  UEXiOS
//
//  Created by Maks Paidych on 28.01.2026.
//

import Foundation

struct UserResponse: Decodable {
    let id: Int?
    let email: String?
    let profile: UserProfile?
    let verification: UserVerification?

    enum CodingKeys: String, CodingKey {
        case id
        case email
        case profile
        case verification
    }
}

struct UserProfile: Decodable {
    let is2faEnabled: Bool?
    let isTxn2faEnabled: Bool?
    let emailVerification: Bool?
    let defaultCurrency: String?

    enum CodingKeys: String, CodingKey {
        case is2faEnabled = "is2FaEnabled"
        case isTxn2faEnabled = "isTxn2FaEnabled"
        case emailVerification
        case defaultCurrency
    }
}

struct UserVerification: Decodable {
    let isAddressVerified: Bool?
    let isIdentityVerified: Bool?
    let isSubVerified: Bool?
    let step: Int?
}
