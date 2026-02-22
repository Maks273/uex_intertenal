//
//  DepositAPIManagerProtocol.swift
//  UEXiOS
//

import Foundation

protocol DepositAPIManagerProtocol: AnyObject, Sendable {
    func getDepositInit() async throws -> DepositInitResponse
    func getDepositPaymentMethods(currencyId: Int) async throws -> DepositPaymentMethodsResponse
    func getDepositWireTransferTypes() async throws -> DepositWireTransferTypesResponse
    func getDepositFeesLimit(request: DepositFeesLimitRequest) async throws -> DepositFeesLimitResponse
    func getDepositConfirmUrl(request: DepositConfirmUrlRequest) async throws -> DepositConfirmUrlResponse
}
