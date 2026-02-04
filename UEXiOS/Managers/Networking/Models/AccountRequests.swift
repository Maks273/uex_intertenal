//
//  AccountRequests.swift
//  UEXiOS
//
//  Created by Maks Paidych on 2026-02-04.
//

import Foundation

struct UpdatePersonalInformationRequest: Encodable {
    var firstName: String?
    var lastName: String?
    var phone: String?
    var countryId: Int?
    var state: String?
    var city: String?
    var address1: String?
    var address2: String?
    var zipCode: String?

    enum CodingKeys: String, CodingKey {
        case firstName = "first_name"
        case lastName = "last_name"
        case phone
        case countryId = "country_id"
        case state
        case city
        case address1 = "address1"
        case address2 = "address2"
        case zipCode = "zip_code"
    }
}

struct UpdateAddressRequest: Encodable {
    var countryId: Int?
    var state: String?
    var city: String?
    var address1: String?
    var address2: String?
    var zipCode: String?

    enum CodingKeys: String, CodingKey {
        case countryId = "country_id"
        case state
        case city
        // Backend expects `address1` / `address2` keys (not snake_case)
        case address1 = "address1"
        case address2 = "address2"
        case zipCode = "zip_code"
    }
}

struct ChangePasswordRequest: Encodable {
    let oldPassword: String
    let newPassword: String
    let passwordConfirmation: String
    let oneTimePassword: String?

    enum CodingKeys: String, CodingKey {
        case oldPassword = "old_password"
        case newPassword = "new_password"
        case passwordConfirmation = "password_confirmation"
        case newPasswordConfirmation = "new_password_confirmation"
        case password = "password"
        case oneTimePassword = "one_time_password"
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(oldPassword, forKey: .oldPassword)
        try container.encode(newPassword, forKey: .newPassword)
        // Some backends validate `new_password_confirmation`, some `password_confirmation`.
        try container.encode(passwordConfirmation, forKey: .passwordConfirmation)
        try container.encode(passwordConfirmation, forKey: .newPasswordConfirmation)
        // Backward compatibility if backend still reads `password`.
        try container.encode(newPassword, forKey: .password)
        if let oneTimePassword, !oneTimePassword.isEmpty {
            try container.encode(oneTimePassword, forKey: .oneTimePassword)
        }
    }
}

