//
//  LoginResposne.swift
//  UEXiOS
//
//  Created by Maks Paidych on 27.11.2025.
//

import Foundation

struct LoginResponse: Decodable {
    let token: String
    let refreshToken: String?
    let twoFactorEnabled: Bool?
    let twoFactorRequired: Bool?
    
    init(token: String, refreshToken: String? = nil, twoFactorEnabled: Bool? = nil, twoFactorRequired: Bool? = nil) {
        self.token = token
        self.refreshToken = refreshToken
        self.twoFactorEnabled = twoFactorEnabled
        self.twoFactorRequired = twoFactorRequired
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        token = try container.decodeIfPresent(String.self, forKey: .token)
            ?? container.decodeIfPresent(String.self, forKey: .accessToken)
            ?? container.decodeIfPresent(String.self, forKey: .access)
            ?? container.decodeIfPresent(String.self, forKey: .accessTokenSnake)
            ?? container.decodeIfPresent(String.self, forKey: .jwt)
            ?? ""
        if token.isEmpty {
            throw DecodingError.keyNotFound(
                CodingKeys.token,
                .init(codingPath: decoder.codingPath, debugDescription: "Missing access token in login response")
            )
        }
        refreshToken = try container.decodeIfPresent(String.self, forKey: .refreshToken)
            ?? container.decodeIfPresent(String.self, forKey: .refreshTokenSnake)
        twoFactorEnabled = try container.decodeIfPresent(Bool.self, forKey: .twoFactorEnabled)
            ?? container.decodeIfPresent(Bool.self, forKey: .twoFaEnabled)
            ?? container.decodeIfPresent(Bool.self, forKey: .isTwoFactorEnabled)
        twoFactorRequired = try container.decodeIfPresent(Bool.self, forKey: .twoFactorRequired)
            ?? container.decodeIfPresent(Bool.self, forKey: .isTwoFactorRequired)
    }
}

private extension LoginResponse {
    enum CodingKeys: String, CodingKey {
        case token
        case accessToken
        case access
        case accessTokenSnake = "access_token"
        case jwt
        case refreshToken
        case refreshTokenSnake = "refresh_token"
        case twoFactorEnabled
        case twoFaEnabled
        case isTwoFactorEnabled
        case twoFactorRequired
        case isTwoFactorRequired
    }
}
