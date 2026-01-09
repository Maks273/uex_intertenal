//
//  AuthAPIManagerProtocol.swift
//  UEXiOS
//
//  Created by Maks Paidych on 09.01.2026.
//

import Foundation

protocol AuthAPIManagerProtocol {
    func login(_ model: LoginRequest) async throws -> DataContainer<LoginResponse>
    func logout() async throws -> NoContent
}

