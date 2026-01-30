//
//  Route.swift
//  DeepLock
//
//  Created by Maks Paidych on 17.10.2025.
//

import Foundation

enum AppRoute: Hashable {
    case launch(APIManagerProtocol)
    case signUpStep1(SignUpViewModel)
    case signUpStep2(SignUpViewModel)
    case confirmEmail(ConfirmEmailViewModel)
    case login(LoginViewModel, Bool)
    case forgotPassword(ForgotPasswordViewModel)
    case forgotPasswordEmailSent(ForgotPasswordViewModel)
    case securityVerification(SecurityVerificationViewModel)
    case dashboard(DashboardViewModel)
    case loggedIn(LoggedInViewModel)
    case notifications(NotificationsViewModel)
    case receiveCryptoStep1(ReceiveCryptoViewModel)
    case receiveCryptoStep2(ReceiveCryptoViewModel)
    case receiveCryptoStep3(ReceiveCryptoViewModel)
    case exchange(ExchangeViewModel)
    case exchangeCreate(ExchangeViewModel)
    case exchangeConfirm(ExchangeViewModel)
    case exchangeComplete(ExchangeViewModel)
    case sendCryptoSelectCrypto(SendCryptoViewModel)
    case sendCryptoSelectNetwork(SendCryptoViewModel)
    case sendCryptoForm(SendCryptoViewModel)
    case sendCryptoConfirm(SendCryptoViewModel)
    case sendCryptoComplete(SendCryptoViewModel)
    case sendCryptoSelectAddress(SendCryptoViewModel)
    case withdrawCashStart(WithdrawCashViewModel)
    case withdrawCashConfirm(WithdrawCashViewModel)
    case withdrawCashComplete(WithdrawCashViewModel)
    case withdrawCashSelectCurrency(WithdrawCashViewModel)
    case withdrawCashSelectPaymentMethod(WithdrawCashViewModel)
    case depositCashStart(DepositCashViewModel)
    case depositCashConfirm(DepositCashViewModel)
    case depositCashComplete(DepositCashViewModel)
    case depositCashSelectCurrency(DepositCashViewModel)
    case depositCashSelectPaymentMethod(DepositCashViewModel)
    case withdrawalSettings(WithdrawalSettingsViewModel)
    case withdrawalSettingsAdd(WithdrawalSettingsViewModel)
    case withdrawalSettingsEdit(WithdrawalSettingsViewModel)
    case withdrawalSettingsSelectType(WithdrawalSettingsViewModel)
    case withdrawalSettingsSelectCountry(WithdrawalSettingsViewModel)
    case accountInformation(AccountFlowViewModel)
    case accountChangeName(AccountFlowViewModel)
    case accountChangePhone(AccountFlowViewModel)
    case accountChangeTimeZone(AccountFlowViewModel)
    case accountChangeCountry(AccountFlowViewModel)
    case accountChangeState(AccountFlowViewModel)
    case accountChangeCity(AccountFlowViewModel)
    case accountChangeAddress1(AccountFlowViewModel)
    case accountChangeAddress2(AccountFlowViewModel)
    case accountChangeEmail(ChangeEmailViewModel)
    case accountChangePassword(ChangePasswordViewModel)
    case accountTwoFactorSettings(TwoFactorSettingsViewModel)
    case accountTwoFactorQRCode
    case accountTwoFactorVerifyCode(TwoFactorVerificationViewModel)
    case accountKycVerification(KycVerificationViewModel)

    static func == (lhs: AppRoute, rhs: AppRoute) -> Bool {
        switch (lhs, rhs) {
        case let (.signUpStep1(vm1), .signUpStep1(vm2)):
            return vm1 === vm2
        case let (.signUpStep2(vm1), .signUpStep2(vm2)):
            return vm1 === vm2
        case let (.confirmEmail(vm1), .confirmEmail(vm2)):
            return vm1 === vm2
        case let (.login(vm1, _), .login(vm2, _)):
            return vm1 === vm2
        case let (.forgotPassword(vm1), .forgotPassword(vm2)):
            return vm1 === vm2
        case let (.forgotPasswordEmailSent(vm1), .forgotPasswordEmailSent(vm2)):
            return vm1 === vm2
        case let (.securityVerification(vm1), .securityVerification(vm2)):
            return vm1 === vm2
        case let (.dashboard(vm1), .dashboard(vm2)):
            return vm1 === vm2
        case let (.loggedIn(vm1), .loggedIn(vm2)):
            return vm1 === vm2
        case let (.notifications(vm1), .notifications(vm2)):
            return vm1 === vm2
        case let (.receiveCryptoStep1(vm1), .receiveCryptoStep1(vm2)):
            return vm1 === vm2
        case let (.receiveCryptoStep2(vm1), .receiveCryptoStep2(vm2)):
            return vm1 === vm2
        case let (.receiveCryptoStep3(vm1), .receiveCryptoStep3(vm2)):
            return vm1 === vm2
        case let (.exchange(vm1), .exchange(vm2)):
            return vm1 === vm2
        case let (.exchangeCreate(vm1), .exchangeCreate(vm2)):
            return vm1 === vm2
        case let (.exchangeConfirm(vm1), .exchangeConfirm(vm2)):
            return vm1 === vm2
        case let (.exchangeComplete(vm1), .exchangeComplete(vm2)):
            return vm1 === vm2
        case let (.sendCryptoSelectCrypto(vm1), .sendCryptoSelectCrypto(vm2)):
            return vm1 === vm2
        case let (.sendCryptoSelectNetwork(vm1), .sendCryptoSelectNetwork(vm2)):
            return vm1 === vm2
        case let (.sendCryptoForm(vm1), .sendCryptoForm(vm2)):
            return vm1 === vm2
        case let (.sendCryptoConfirm(vm1), .sendCryptoConfirm(vm2)):
            return vm1 === vm2
        case let (.sendCryptoComplete(vm1), .sendCryptoComplete(vm2)):
            return vm1 === vm2
        case let (.sendCryptoSelectAddress(vm1), .sendCryptoSelectAddress(vm2)):
            return vm1 === vm2
        case let (.withdrawCashStart(vm1), .withdrawCashStart(vm2)):
            return vm1 === vm2
        case let (.withdrawCashConfirm(vm1), .withdrawCashConfirm(vm2)):
            return vm1 === vm2
        case let (.withdrawCashComplete(vm1), .withdrawCashComplete(vm2)):
            return vm1 === vm2
        case let (.withdrawCashSelectCurrency(vm1), .withdrawCashSelectCurrency(vm2)):
            return vm1 === vm2
        case let (.withdrawCashSelectPaymentMethod(vm1), .withdrawCashSelectPaymentMethod(vm2)):
            return vm1 === vm2
        case let (.depositCashStart(vm1), .depositCashStart(vm2)):
            return vm1 === vm2
        case let (.depositCashConfirm(vm1), .depositCashConfirm(vm2)):
            return vm1 === vm2
        case let (.depositCashComplete(vm1), .depositCashComplete(vm2)):
            return vm1 === vm2
        case let (.depositCashSelectCurrency(vm1), .depositCashSelectCurrency(vm2)):
            return vm1 === vm2
        case let (.depositCashSelectPaymentMethod(vm1), .depositCashSelectPaymentMethod(vm2)):
            return vm1 === vm2
        case let (.withdrawalSettings(vm1), .withdrawalSettings(vm2)):
            return vm1 === vm2
        case let (.withdrawalSettingsAdd(vm1), .withdrawalSettingsAdd(vm2)):
            return vm1 === vm2
        case let (.withdrawalSettingsEdit(vm1), .withdrawalSettingsEdit(vm2)):
            return vm1 === vm2
        case let (.withdrawalSettingsSelectType(vm1), .withdrawalSettingsSelectType(vm2)):
            return vm1 === vm2
        case let (.withdrawalSettingsSelectCountry(vm1), .withdrawalSettingsSelectCountry(vm2)):
            return vm1 === vm2
        case let (.accountInformation(vm1), .accountInformation(vm2)):
            return vm1 === vm2
        case let (.accountChangeName(vm1), .accountChangeName(vm2)):
            return vm1 === vm2
        case let (.accountChangePhone(vm1), .accountChangePhone(vm2)):
            return vm1 === vm2
        case let (.accountChangeTimeZone(vm1), .accountChangeTimeZone(vm2)):
            return vm1 === vm2
        case let (.accountChangeCountry(vm1), .accountChangeCountry(vm2)):
            return vm1 === vm2
        case let (.accountChangeState(vm1), .accountChangeState(vm2)):
            return vm1 === vm2
        case let (.accountChangeCity(vm1), .accountChangeCity(vm2)):
            return vm1 === vm2
        case let (.accountChangeAddress1(vm1), .accountChangeAddress1(vm2)):
            return vm1 === vm2
        case let (.accountChangeAddress2(vm1), .accountChangeAddress2(vm2)):
            return vm1 === vm2
        case let (.accountChangeEmail(vm1), .accountChangeEmail(vm2)):
            return vm1 === vm2
        case let (.accountChangePassword(vm1), .accountChangePassword(vm2)):
            return vm1 === vm2
        case let (.accountTwoFactorSettings(vm1), .accountTwoFactorSettings(vm2)):
            return vm1 === vm2
        case let (.accountTwoFactorVerifyCode(vm1), .accountTwoFactorVerifyCode(vm2)):
            return vm1 === vm2
        case (.accountTwoFactorQRCode, .accountTwoFactorQRCode):
            return true
        case let (.accountKycVerification(vm1), .accountKycVerification(vm2)):
            return vm1 === vm2
        default:
            return false
        }
    }
    
    func hash(into hasher: inout Hasher) {
        switch self {
        case let .signUpStep1(vm):
            hasher.combine(ObjectIdentifier(vm))
        case let .signUpStep2(vm):
            hasher.combine(ObjectIdentifier(vm))
        case let .confirmEmail(vm):
            hasher.combine(ObjectIdentifier(vm))
        case let .login(vm, _):
            hasher.combine(ObjectIdentifier(vm))
        case let .forgotPassword(vm):
            hasher.combine(ObjectIdentifier(vm))
        case let .forgotPasswordEmailSent(vm):
            hasher.combine(ObjectIdentifier(vm))
        case let .securityVerification(vm):
            hasher.combine(ObjectIdentifier(vm))
        case let .dashboard(vm):
            hasher.combine(ObjectIdentifier(vm))
        case let .loggedIn(vm):
            hasher.combine(ObjectIdentifier(vm))
        case let .notifications(vm):
            hasher.combine(ObjectIdentifier(vm))
        case let .receiveCryptoStep1(vm):
            hasher.combine(ObjectIdentifier(vm))
        case let .receiveCryptoStep2(vm):
            hasher.combine(ObjectIdentifier(vm))
        case let .receiveCryptoStep3(vm):
            hasher.combine(ObjectIdentifier(vm))
        case let .exchange(vm):
            hasher.combine(ObjectIdentifier(vm))
        case let .exchangeCreate(vm):
            hasher.combine(ObjectIdentifier(vm))
        case let .exchangeConfirm(vm):
            hasher.combine(ObjectIdentifier(vm))
        case let .exchangeComplete(vm):
            hasher.combine(ObjectIdentifier(vm))
        case let .sendCryptoSelectCrypto(vm):
            hasher.combine(ObjectIdentifier(vm))
        case let .sendCryptoSelectNetwork(vm):
            hasher.combine(ObjectIdentifier(vm))
        case let .sendCryptoForm(vm):
            hasher.combine(ObjectIdentifier(vm))
        case let .sendCryptoConfirm(vm):
            hasher.combine(ObjectIdentifier(vm))
        case let .sendCryptoComplete(vm):
            hasher.combine(ObjectIdentifier(vm))
        case let .sendCryptoSelectAddress(vm):
            hasher.combine(ObjectIdentifier(vm))
        case let .withdrawCashStart(vm):
            hasher.combine(ObjectIdentifier(vm))
        case let .withdrawCashConfirm(vm):
            hasher.combine(ObjectIdentifier(vm))
        case let .withdrawCashComplete(vm):
            hasher.combine(ObjectIdentifier(vm))
        case let .withdrawCashSelectCurrency(vm):
            hasher.combine(ObjectIdentifier(vm))
        case let .withdrawCashSelectPaymentMethod(vm):
            hasher.combine(ObjectIdentifier(vm))
        case let .depositCashStart(vm):
            hasher.combine(ObjectIdentifier(vm))
        case let .depositCashConfirm(vm):
            hasher.combine(ObjectIdentifier(vm))
        case let .depositCashComplete(vm):
            hasher.combine(ObjectIdentifier(vm))
        case let .depositCashSelectCurrency(vm):
            hasher.combine(ObjectIdentifier(vm))
        case let .depositCashSelectPaymentMethod(vm):
            hasher.combine(ObjectIdentifier(vm))
        case let .withdrawalSettings(vm):
            hasher.combine(ObjectIdentifier(vm))
        case let .withdrawalSettingsAdd(vm):
            hasher.combine(ObjectIdentifier(vm))
        case let .withdrawalSettingsEdit(vm):
            hasher.combine(ObjectIdentifier(vm))
        case let .withdrawalSettingsSelectType(vm):
            hasher.combine(ObjectIdentifier(vm))
        case let .withdrawalSettingsSelectCountry(vm):
            hasher.combine(ObjectIdentifier(vm))
        case let .accountInformation(vm):
            hasher.combine(ObjectIdentifier(vm))
        case let .accountChangeName(vm):
            hasher.combine(ObjectIdentifier(vm))
        case let .accountChangePhone(vm):
            hasher.combine(ObjectIdentifier(vm))
        case let .accountChangeTimeZone(vm):
            hasher.combine(ObjectIdentifier(vm))
        case let .accountChangeCountry(vm):
            hasher.combine(ObjectIdentifier(vm))
        case let .accountChangeState(vm):
            hasher.combine(ObjectIdentifier(vm))
        case let .accountChangeCity(vm):
            hasher.combine(ObjectIdentifier(vm))
        case let .accountChangeAddress1(vm):
            hasher.combine(ObjectIdentifier(vm))
        case let .accountChangeAddress2(vm):
            hasher.combine(ObjectIdentifier(vm))
        case let .accountChangeEmail(vm):
            hasher.combine(ObjectIdentifier(vm))
        case let .accountChangePassword(vm):
            hasher.combine(ObjectIdentifier(vm))
        case let .accountTwoFactorSettings(vm):
            hasher.combine(ObjectIdentifier(vm))
        case .accountTwoFactorQRCode:
            hasher.combine("accountTwoFactorQRCode")
        case let .accountTwoFactorVerifyCode(vm):
            hasher.combine(ObjectIdentifier(vm))
        case let .accountKycVerification(vm):
            hasher.combine(ObjectIdentifier(vm))
        default:
            break
        }
    }
}

