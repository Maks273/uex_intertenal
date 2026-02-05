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

struct StatusMessageResponse: Decodable {
    let status: Bool
    let message: String
}

/// Some endpoints respond with `{ "success": true, "message": "..." }`.
struct SuccessMessageResponse: Decodable {
    let success: Bool
    let message: String
}

/// Response returned by `POST /api/profile/upload-profile-image`.
///
/// Backend response shape observed:
/// - `{ "status": true, "message": "Successfully uploaded image" }`
///
/// Some environments may also include updated picture fields in `data`.
struct UploadProfileImageResult: Decodable {
    let status: Bool
    let message: String
    let data: UploadProfileImageData?
}

struct UploadProfileImageData: Decodable {
    let picture: String?
    let pictureThumb: String?

    enum CodingKeys: String, CodingKey {
        case picture
        case pictureThumb = "picture_thumb"
    }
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

struct TwoFactorVerifyRequest: Encodable {
    let token: String
    let oneTimePassword: String

    enum CodingKeys: String, CodingKey {
        case oneTimePassword = "one_time_password"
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
