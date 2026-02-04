//
//  AccountAPIManagerProtocol.swift
//  UEXiOS
//
//  Created by Maks Paidych on 03.02.2026.
//

import Foundation

protocol AccountAPIManagerProtocol {
    func getUser() async throws -> DataContainer<UserResponse>
    func uploadProfileImage(_ data: Data, fileName: String, mimeType: String) async throws -> UploadProfileImageResult
    func updatePersonalInformation(_ request: UpdatePersonalInformationRequest) async throws -> DataContainer<SuccessResponse>
    func updateAddress(_ request: UpdateAddressRequest) async throws -> DataContainer<SuccessResponse>
    func changePassword(_ request: ChangePasswordRequest) async throws -> DataContainer<SuccessResponse>
}
