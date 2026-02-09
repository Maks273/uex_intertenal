//
//  AuthRefreshModels.swift
//  UEXiOS
//
//  Created by Maks Paidych on 2026-02-09.
//

import Foundation

struct RefreshTokenRequest: Encodable {
    let refreshToken: String

    enum CodingKeys: String, CodingKey {
        case refreshToken = "refresh_token"
    }
}

/// Backend shape varies; decode common key variants.
struct RefreshTokenResponse: Decodable {
    let accessToken: String
    let refreshToken: String?

    init(accessToken: String, refreshToken: String? = nil) {
        self.accessToken = accessToken
        self.refreshToken = refreshToken
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        accessToken = try c.decodeIfPresent(String.self, forKey: .accessToken)
            ?? c.decodeIfPresent(String.self, forKey: .accessTokenSnake)
            ?? c.decodeIfPresent(String.self, forKey: .token)
            ?? c.decodeIfPresent(String.self, forKey: .access)
            ?? ""

        if accessToken.isEmpty {
            throw DecodingError.keyNotFound(
                CodingKeys.accessToken,
                .init(codingPath: decoder.codingPath, debugDescription: "Missing access token in refresh response")
            )
        }

        refreshToken = try c.decodeIfPresent(String.self, forKey: .refreshToken)
            ?? c.decodeIfPresent(String.self, forKey: .refreshTokenSnake)
    }

    private enum CodingKeys: String, CodingKey {
        case accessToken
        case accessTokenSnake = "access_token"
        case token
        case access
        case refreshToken
        case refreshTokenSnake = "refresh_token"
    }
}

