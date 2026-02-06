//
//  RegistrationRequest.swift
//  UEXiOS
//
//  Created by Cursor on 29.01.2026.
//

import Foundation

struct RegistrationRequest: Encodable {
    let firstName: String
    let lastName: String
    let email: String
    let password: String
    let passwordConfirmation: String
    let defaultCountry: String?
    let carrierCode: String?
    let formattedPhone: String?
    let phone: String?
    let type: String
    let code: String?
}

struct RegistrationEmailCheckRequest: Encodable {
    let email: String
}
