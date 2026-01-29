//
//  SuccessResponse.swift
//  UEXiOS
//
//  Created by Maks Paidych on 13.08.2025.
//

import Foundation

struct SuccessResponse: Decodable {
    let message: String
}

struct RegistrationResponse: Decodable {
    let response: RegistrationResponseBody
}

struct RegistrationResponseBody: Decodable {
    let status: RegistrationStatus
    let records: RegistrationRecords
}

struct RegistrationStatus: Decodable {
    let message: String
    let code: Int
}

struct RegistrationRecords: Decodable {
    let status: Bool
    let success: String
}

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
}

struct RegistrationEmailCheckRequest: Encodable {
    let email: String
}

struct TwoFactorCodeRequest: Encodable {
    let code: String
}

struct TwoFactorVerificationRequest: Encodable {
    let token: String
    let oneTimePassword: String
    let twoStepVerificationType: String
    let rememberOtp: Bool
    let browserFingerprint: String

    enum CodingKeys: String, CodingKey {
        case token = "_token"
        case oneTimePassword = "one_time_password"
        case twoStepVerificationType = "two_step_verification_type"
        case rememberOtp = "remember_otp"
        case browserFingerprint = "browser_fingerprint"
    }
}

struct TwoFactorTransactionRequest: Encodable {
    let enabled: Bool
}

struct TwoFactorSecretResponse: Decodable {
    let secret: String?
    let qrCode: String?
    let otpauthUrl: String?
}
