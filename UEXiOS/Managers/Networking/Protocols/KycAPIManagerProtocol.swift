//
//  KycAPIManagerProtocol.swift
//  UEXiOS
//
//  Created by Maks Paidych on 06.02.2026.
//

import Foundation

protocol KycAPIManagerProtocol {
    func getAllKycDocuments() async throws -> DataContainer<[KycDocumentResponse]>
    func storeKycDocument(_ request: KycDocumentStoreRequest, file: KycUploadFile) async throws -> DataContainer<SuccessResponse>
    func getSumSubAccessToken() async throws -> DataContainer<SumSubAccessTokenResponse>
    func getSumSubLimitedVolume() async throws -> SumSubLimitedVolumeResponse
    func getSumSubRejectedStatus() async throws -> SumSubRejectedStatusResponse
}

