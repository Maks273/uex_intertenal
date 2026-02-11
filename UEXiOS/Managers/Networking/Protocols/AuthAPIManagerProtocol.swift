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
    func registerDeviceToken(_ deviceToken: String) async throws -> NoContent
    func removeDeviceToken(_ deviceToken: String) async throws -> NoContent
    func checkRegistrationEmail(_ email: String) async throws -> DataContainer<SuccessResponse>
    func register(_ request: RegistrationRequest) async throws -> RegistrationResponse
    func resetPassword(email: String) async throws -> OptionalDataContainer<NoContent>
    func verifyTwoFactorCode(_ request: TwoFactorVerifyRequest) async throws -> DataContainer<SuccessResponse>
    func disableTwoFactor(_ request: TwoFactorCodeRequest) async throws -> DataContainer<SuccessResponse>
    func enableTwoFactor(_ request: TwoFactorCodeRequest) async throws -> DataContainer<SuccessResponse>
    func generateTwoFactorSecret() async throws -> DataContainer<TwoFactorSecretResponse>
    func toggleTwoFactorTransactions(_ request: TwoFactorTransactionRequest) async throws -> DataContainer<SuccessResponse>
    func fetchUserData(token: String) async throws -> UserResponse
}

