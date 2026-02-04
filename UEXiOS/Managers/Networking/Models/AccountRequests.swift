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
    let oneTimePassword: String

    enum CodingKeys: String, CodingKey {
        case oldPassword = "old_password"
        case newPassword = "new_password"
        case oneTimePassword = "one_time_password"
    }
}

