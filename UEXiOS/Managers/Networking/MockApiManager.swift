//
//  MockApiManager.swift
//  UEXiOS
//
//  Created by Maks Paidych on 12.08.2025.
//

import Foundation

class MockApiManager: APIManagerProtocol {
    var shouldThrowError = false
    
    func login(_ model: LoginRequest) async throws -> DataContainer<LoginResponse> {
        return DataContainer(data: LoginResponse(token: ""), status: true)
    }
}

