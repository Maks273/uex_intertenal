//
//  AccountRequests.swift
//  UEXiOS
//
//  Created by Maks Paidych on 2026-02-04.
//

import Foundation

struct UpdatePersonalInformationRequest: Encodable {
    let firstName: String
    let lastName: String
    let phone: String
    let countryId: Int
    let state: String
    let city: String
    let address1: String
    let address2: String
    let zipCode: String
    
    /// Workaround for backend bug: uniqueness validation may fail when sending the current user's unchanged phone.
    /// When set to `true`, `phone` will be omitted from the encoded payload.
    var omitPhone: Bool = false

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
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(firstName, forKey: .firstName)
        try container.encode(lastName, forKey: .lastName)
        if !omitPhone {
            try container.encode(phone, forKey: .phone)
        }
        try container.encode(countryId, forKey: .countryId)
        try container.encode(state, forKey: .state)
        try container.encode(city, forKey: .city)
        try container.encode(address1, forKey: .address1)
        try container.encode(address2, forKey: .address2)
        try container.encode(zipCode, forKey: .zipCode)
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

