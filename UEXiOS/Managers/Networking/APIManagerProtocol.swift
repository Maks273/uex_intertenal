//
//  APIManagerProtocol.swift
//  UEXiOS
//
//  Created by Maks Paidych on 07.08.2025.
//

import Foundation

protocol APIManagerProtocol {
    func login(_ model: LoginRequest) async throws -> DataContainer<LoginResponse>
}
