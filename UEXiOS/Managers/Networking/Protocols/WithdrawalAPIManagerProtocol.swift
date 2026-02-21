//
//  WithdrawalAPIManagerProtocol.swift
//  UEXiOS
//
//  Created by Maks Paidych on 23.01.2026.
//

import Foundation

protocol WithdrawalAPIManagerProtocol {
    func getFiatWithdrawalPaymentMethods() async throws -> DataContainer<[WithdrawalPaymentMethodResponse]>
    func getWithdrawalLimitsDay() async throws -> DataContainer<WithdrawalLimitsDayResponse>
    func getWithdrawalLimits() async throws -> DataContainer<WithdrawalLimitsResponse>
    func getCountries() async throws -> DataContainer<[CountryResponse]>
    func getWithdrawalSettings() async throws -> DataContainer<[WithdrawalSettingResponse]>
    func createWithdrawalSetting(_ request: CreateWithdrawalSettingRequest) async throws -> DataContainer<WithdrawalSettingResponse>
    func updateWithdrawalSetting(_ request: UpdateWithdrawalSettingRequest) async throws -> DataContainer<WithdrawalSettingResponse>
    func deleteWithdrawalSetting(_ request: DeleteWithdrawalSettingRequest) async throws -> DataContainer<SuccessResponse>
    func getAllowedWithdrawalCurrencies(_ request: AllowWithdrawalCurrenciesRequest) async throws -> DataContainer<[CurrencyDetail]>
    func checkFiatWithdrawalLimit(_ request: CheckFiatWithdrawalLimitRequest) async throws -> DataContainer<FiatWithdrawalLimitResponse>
    func createFiatWithdrawal(_ request: CreateFiatWithdrawalRequest) async throws -> DataContainer<FiatWithdrawalCreateResponse>
    func sendWithdrawalEmailCode(withdrawalsSettingId: Int, address: String) async throws -> DataContainer<SendEmailCodeResponse>

    // MARK: - Crypto withdrawal
    func getCryptoAvailableBalance(currencyId: Int) async throws -> CryptoAvailableBalanceResponse
    func checkCryptoWithdrawalLimit(_ request: CheckCryptoWithdrawalLimitRequest) async throws -> CheckCryptoWithdrawalLimitResponse
    func createCryptoWithdrawal(_ request: CreateCryptoWithdrawalRequest) async throws -> CreateCryptoWithdrawalResponse
}

