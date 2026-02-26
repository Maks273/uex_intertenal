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
    /// JWT token when backend returns it (e.g. web flow); then user is logged in immediately.
    let token: String?
    let refreshToken: String?

    enum CodingKeys: String, CodingKey {
        case status
        case success
        case token
        case refreshToken = "refresh_token"
    }

    init(status: Bool, success: String, token: String? = nil, refreshToken: String? = nil) {
        self.status = status
        self.success = success
        self.token = token
        self.refreshToken = refreshToken
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        status = try c.decode(Bool.self, forKey: .status)
        success = try c.decode(String.self, forKey: .success)
        token = try c.decodeIfPresent(String.self, forKey: .token)
        refreshToken = try c.decodeIfPresent(String.self, forKey: .refreshToken)
    }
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
    let code: String?
    
    enum CodingKeys: String, CodingKey {
        case firstName = "first_name"
        case lastName = "last_name"
        case email, password
        case passwordConfirmation = "password_confirmation"
        case defaultCountry, carrierCode
        case formattedPhone = "formattedPhone"
        case phone,type,code
    }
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

// MARK: - KYC

struct KycUploadFile {
    let data: Data
    let fileName: String
    let mimeType: String
}

struct KycDocumentStoreRequest {
    let verificationType: String // "identity" | "address"
    let identityType: String? // for identity only (passport/national_id/driving_license)
    let identityNumber: String? // for identity only
}

/// `GET /api/doc/get-all-docs` returns snake_case keys. `JSONDecoder` in this project may use
/// `.convertFromSnakeCase`, so we decode both variants to be safe.
struct KycDocumentResponse: Decodable, Identifiable {
    let backendId: Int?
    let userId: Int?
    let filename: String?
    let originalname: String?
    let verificationType: String?
    let identityType: String?
    let identityNumber: String?
    let status: String?

    var id: String { backendId.map(String.init) ?? (filename ?? UUID().uuidString) }

    private struct AnyCodingKey: CodingKey {
        var stringValue: String
        var intValue: Int?
        init?(stringValue: String) { self.stringValue = stringValue; self.intValue = nil }
        init?(intValue: Int) { self.stringValue = String(intValue); self.intValue = intValue }
        init(_ string: String) { self.stringValue = string; self.intValue = nil }
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)

        func decodeFirst<T: Decodable>(_ type: T.Type, _ keys: [String]) -> T? {
            for key in keys {
                do { return try container.decode(T.self, forKey: AnyCodingKey(key)) } catch { continue }
            }
            return nil
        }

        backendId = decodeFirst(Int.self, ["id", "backendId"])
        userId = decodeFirst(Int.self, ["user_id", "userId"])
        filename = decodeFirst(String.self, ["filename"])
        originalname = decodeFirst(String.self, ["originalname", "originalName"])
        verificationType = decodeFirst(String.self, ["verification_type", "verificationType"])
        identityType = decodeFirst(String.self, ["identity_type", "identityType"])
        identityNumber = decodeFirst(String.self, ["identity_number", "identityNumber"])
        status = decodeFirst(String.self, ["status"])
    }
}

// MARK: - SumSub (KYC Tier 2)

struct SumSubAccessTokenResponse: Decodable {
    let token: String

    enum CodingKeys: String, CodingKey {
        case token
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        token = try c.decode(String.self, forKey: .token)
    }

    init(token: String) {
        self.token = token
    }
}

/// GET /api/sumsub/get-limited-volume — volume threshold for Sumsub verification.
struct SumSubLimitedVolumeResponse: Decodable {
    let minVolume: Int

    enum CodingKeys: String, CodingKey {
        case minVolume = "min_volume"
    }
}

/// POST /api/sumsub/rejected-status — verification status and rejection reasons.
struct SumSubRejectedStatusResponse: Decodable {
    let status: Bool?
    let reviewStatus: String?
    let reviewAnswer: String?
    let moderationComment: String?
    let rejectLabels: [String]?
    let currentStatus: String?

    init(status: Bool? = nil, reviewStatus: String? = nil, reviewAnswer: String? = nil, moderationComment: String? = nil, rejectLabels: [String]? = nil, currentStatus: String? = nil) {
        self.status = status
        self.reviewStatus = reviewStatus
        self.reviewAnswer = reviewAnswer
        self.moderationComment = moderationComment
        self.rejectLabels = rejectLabels
        self.currentStatus = currentStatus
    }

    private struct AnyKey: CodingKey {
        var stringValue: String
        var intValue: Int? { nil }
        init(_ s: String) { stringValue = s }
        init?(stringValue: String) { self.stringValue = stringValue }
        init?(intValue: Int) { nil }
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: AnyKey.self)
        func str(_ keys: [String]) -> String? {
            keys.compactMap { try? c.decodeIfPresent(String.self, forKey: AnyKey($0)) }.first
        }
        func arr(_ keys: [String]) -> [String]? {
            keys.compactMap { try? c.decodeIfPresent([String].self, forKey: AnyKey($0)) }.first
        }
        status = try c.decodeIfPresent(Bool.self, forKey: AnyKey("status"))
        reviewStatus = str(["review_status", "reviewStatus"])
        reviewAnswer = str(["review_answer", "reviewAnswer"])
        moderationComment = str(["moderation_comment", "moderationComment"])
        rejectLabels = arr(["reject_labels", "rejectLabels"])
        currentStatus = str(["current_status", "currentStatus"])
    }
}
