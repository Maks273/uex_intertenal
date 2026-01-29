//
//  LoginResposne.swift
//  UEXiOS
//
//  Created by Maks Paidych on 27.11.2025.
//

import Foundation

struct LoginResponse: Decodable {
    let token: String
    let twoFactorEnabled: Bool?
    let twoFactorRequired: Bool?
    
    init(token: String, twoFactorEnabled: Bool? = nil, twoFactorRequired: Bool? = nil) {
        self.token = token
        self.twoFactorEnabled = twoFactorEnabled
        self.twoFactorRequired = twoFactorRequired
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        token = try container.decode(String.self, forKey: .token)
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
        case twoFactorEnabled
        case twoFaEnabled
        case isTwoFactorEnabled
        case twoFactorRequired
        case isTwoFactorRequired
    }
}
