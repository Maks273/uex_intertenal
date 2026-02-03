//
//  AccountAPIManagerProtocol.swift
//  UEXiOS
//
//  Created by Maks Paidych on 03.02.2026.
//

import Foundation

protocol AccountAPIManagerProtocol {
    func getUser() async throws -> DataContainer<UserResponse>
    func uploadProfileImage(_ data: Data) async throws -> String

}
