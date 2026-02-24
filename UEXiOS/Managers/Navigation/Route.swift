//
//  Route.swift
//  DeepLock
//
//  Created by Maks Paidych on 17.10.2025.
//
//  When adding a new case: (1) add it here, (2) add matching branch in Router.view(for:),
//  (3) add equality and hash(into:) for the new case in the manual implementations below.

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
    case depositWebView
    case sendCryptoWebView(path: String)
    case depositCashStart(DepositCashViewModel)
    case depositCashConfirm(DepositCashViewModel)
    case depositCashComplete(DepositCashViewModel)
    case depositCashSelectCurrency(DepositCashViewModel)
    case depositCashSelectTransferType(DepositCashViewModel)
    case depositCashSelectPaymentMethod(DepositCashViewModel)
    case buyCrypto(BuyCryptoViewModel)
    case buyCryptoConfirm(BuyCryptoViewModel)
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
    case accountTwoFactorQRCode(TwoFactorSetupViewModel)
    case accountTwoFactorVerifyCode(TwoFactorVerificationViewModel)
    case accountKycVerification(KycVerificationViewModel)
    case accountKycAddressForm(AccountFlowViewModel)
    case accountEditAvatar(AccountFlowViewModel)
    case cryptoWalletDetail(CryptoWalletDetailViewModel)

    static func == (lhs: AppRoute, rhs: AppRoute) -> Bool {
        switch (lhs, rhs) {
        case let (.launch(api1), .launch(api2)):
            return api1 === api2
        case let (.signUpStep1(vm1), .signUpStep1(vm2)):
            return vm1 === vm2
        case let (.signUpStep2(vm1), .signUpStep2(vm2)):
            return vm1 === vm2
        case let (.confirmEmail(vm1), .confirmEmail(vm2)):
            return vm1 === vm2
        case let (.login(vm1, opened1), .login(vm2, opened2)):
            return vm1 === vm2 && opened1 == opened2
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
        case (.depositWebView, .depositWebView):
            return true
        case let (.sendCryptoWebView(p1), .sendCryptoWebView(p2)):
            return p1 == p2
        case let (.depositCashStart(vm1), .depositCashStart(vm2)):
            return vm1 === vm2
        case let (.depositCashConfirm(vm1), .depositCashConfirm(vm2)):
            return vm1 === vm2
        case let (.depositCashComplete(vm1), .depositCashComplete(vm2)):
            return vm1 === vm2
        case let (.depositCashSelectCurrency(vm1), .depositCashSelectCurrency(vm2)):
            return vm1 === vm2
        case let (.depositCashSelectTransferType(vm1), .depositCashSelectTransferType(vm2)):
            return vm1 === vm2
        case let (.depositCashSelectPaymentMethod(vm1), .depositCashSelectPaymentMethod(vm2)):
            return vm1 === vm2
        case let (.buyCrypto(vm1), .buyCrypto(vm2)):
            return vm1 === vm2
        case let (.buyCryptoConfirm(vm1), .buyCryptoConfirm(vm2)):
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
        case let (.accountTwoFactorQRCode(vm1), .accountTwoFactorQRCode(vm2)):
            return vm1 === vm2
        case let (.accountKycVerification(vm1), .accountKycVerification(vm2)):
            return vm1 === vm2
        case let (.accountKycAddressForm(vm1), .accountKycAddressForm(vm2)):
            return vm1 === vm2
        case let (.accountEditAvatar(vm1), .accountEditAvatar(vm2)):
            return vm1 === vm2
        case let (.cryptoWalletDetail(vm1), .cryptoWalletDetail(vm2)):
            return vm1 === vm2
        default:
            return false
        }
    }
    
    func hash(into hasher: inout Hasher) {
        switch self {
        case let .launch(api):
            hasher.combine("launch")
            hasher.combine(ObjectIdentifier(api))
        case let .signUpStep1(vm):
            hasher.combine("signUpStep1")
            hasher.combine(ObjectIdentifier(vm))
        case let .signUpStep2(vm):
            hasher.combine("signUpStep2")
            hasher.combine(ObjectIdentifier(vm))
        case let .confirmEmail(vm):
            hasher.combine("confirmEmail")
            hasher.combine(ObjectIdentifier(vm))
        case let .login(vm, openedFromEmailConfirmation):
            hasher.combine("login")
            hasher.combine(ObjectIdentifier(vm))
            hasher.combine(openedFromEmailConfirmation)
        case let .forgotPassword(vm):
            hasher.combine("forgotPassword")
            hasher.combine(ObjectIdentifier(vm))
        case let .forgotPasswordEmailSent(vm):
            hasher.combine("forgotPasswordEmailSent")
            hasher.combine(ObjectIdentifier(vm))
        case let .securityVerification(vm):
            hasher.combine("securityVerification")
            hasher.combine(ObjectIdentifier(vm))
        case let .dashboard(vm):
            hasher.combine("dashboard")
            hasher.combine(ObjectIdentifier(vm))
        case let .loggedIn(vm):
            hasher.combine("loggedIn")
            hasher.combine(ObjectIdentifier(vm))
        case let .notifications(vm):
            hasher.combine("notifications")
            hasher.combine(ObjectIdentifier(vm))
        case let .receiveCryptoStep1(vm):
            hasher.combine("receiveCryptoStep1")
            hasher.combine(ObjectIdentifier(vm))
        case let .receiveCryptoStep2(vm):
            hasher.combine("receiveCryptoStep2")
            hasher.combine(ObjectIdentifier(vm))
        case let .receiveCryptoStep3(vm):
            hasher.combine("receiveCryptoStep3")
            hasher.combine(ObjectIdentifier(vm))
        case let .exchange(vm):
            hasher.combine("exchange")
            hasher.combine(ObjectIdentifier(vm))
        case let .exchangeCreate(vm):
            hasher.combine("exchangeCreate")
            hasher.combine(ObjectIdentifier(vm))
        case let .exchangeConfirm(vm):
            hasher.combine("exchangeConfirm")
            hasher.combine(ObjectIdentifier(vm))
        case let .exchangeComplete(vm):
            hasher.combine("exchangeComplete")
            hasher.combine(ObjectIdentifier(vm))
        case let .sendCryptoSelectCrypto(vm):
            hasher.combine("sendCryptoSelectCrypto")
            hasher.combine(ObjectIdentifier(vm))
        case let .sendCryptoSelectNetwork(vm):
            hasher.combine("sendCryptoSelectNetwork")
            hasher.combine(ObjectIdentifier(vm))
        case let .sendCryptoForm(vm):
            hasher.combine("sendCryptoForm")
            hasher.combine(ObjectIdentifier(vm))
        case let .sendCryptoConfirm(vm):
            hasher.combine("sendCryptoConfirm")
            hasher.combine(ObjectIdentifier(vm))
        case let .sendCryptoComplete(vm):
            hasher.combine("sendCryptoComplete")
            hasher.combine(ObjectIdentifier(vm))
        case let .sendCryptoSelectAddress(vm):
            hasher.combine("sendCryptoSelectAddress")
            hasher.combine(ObjectIdentifier(vm))
        case let .withdrawCashStart(vm):
            hasher.combine("withdrawCashStart")
            hasher.combine(ObjectIdentifier(vm))
        case let .withdrawCashConfirm(vm):
            hasher.combine("withdrawCashConfirm")
            hasher.combine(ObjectIdentifier(vm))
        case let .withdrawCashComplete(vm):
            hasher.combine("withdrawCashComplete")
            hasher.combine(ObjectIdentifier(vm))
        case let .withdrawCashSelectCurrency(vm):
            hasher.combine("withdrawCashSelectCurrency")
            hasher.combine(ObjectIdentifier(vm))
        case let .withdrawCashSelectPaymentMethod(vm):
            hasher.combine("withdrawCashSelectPaymentMethod")
            hasher.combine(ObjectIdentifier(vm))
        case .depositWebView:
            hasher.combine("depositWebView")
        case let .sendCryptoWebView(path):
            hasher.combine("sendCryptoWebView")
            hasher.combine(path)
        case let .depositCashStart(vm):
            hasher.combine("depositCashStart")
            hasher.combine(ObjectIdentifier(vm))
        case let .depositCashConfirm(vm):
            hasher.combine("depositCashConfirm")
            hasher.combine(ObjectIdentifier(vm))
        case let .depositCashComplete(vm):
            hasher.combine("depositCashComplete")
            hasher.combine(ObjectIdentifier(vm))
        case let .depositCashSelectCurrency(vm):
            hasher.combine("depositCashSelectCurrency")
            hasher.combine(ObjectIdentifier(vm))
        case let .depositCashSelectTransferType(vm):
            hasher.combine("depositCashSelectTransferType")
            hasher.combine(ObjectIdentifier(vm))
        case let .depositCashSelectPaymentMethod(vm):
            hasher.combine("depositCashSelectPaymentMethod")
            hasher.combine(ObjectIdentifier(vm))
        case let .buyCrypto(vm):
            hasher.combine("buyCrypto")
            hasher.combine(ObjectIdentifier(vm))
        case let .buyCryptoConfirm(vm):
            hasher.combine("buyCryptoConfirm")
            hasher.combine(ObjectIdentifier(vm))
        case let .withdrawalSettings(vm):
            hasher.combine("withdrawalSettings")
            hasher.combine(ObjectIdentifier(vm))
        case let .withdrawalSettingsAdd(vm):
            hasher.combine("withdrawalSettingsAdd")
            hasher.combine(ObjectIdentifier(vm))
        case let .withdrawalSettingsEdit(vm):
            hasher.combine("withdrawalSettingsEdit")
            hasher.combine(ObjectIdentifier(vm))
        case let .withdrawalSettingsSelectType(vm):
            hasher.combine("withdrawalSettingsSelectType")
            hasher.combine(ObjectIdentifier(vm))
        case let .withdrawalSettingsSelectCountry(vm):
            hasher.combine("withdrawalSettingsSelectCountry")
            hasher.combine(ObjectIdentifier(vm))
        case let .accountInformation(vm):
            hasher.combine("accountInformation")
            hasher.combine(ObjectIdentifier(vm))
        case let .accountChangeName(vm):
            hasher.combine("accountChangeName")
            hasher.combine(ObjectIdentifier(vm))
        case let .accountChangePhone(vm):
            hasher.combine("accountChangePhone")
            hasher.combine(ObjectIdentifier(vm))
        case let .accountChangeTimeZone(vm):
            hasher.combine("accountChangeTimeZone")
            hasher.combine(ObjectIdentifier(vm))
        case let .accountChangeCountry(vm):
            hasher.combine("accountChangeCountry")
            hasher.combine(ObjectIdentifier(vm))
        case let .accountChangeState(vm):
            hasher.combine("accountChangeState")
            hasher.combine(ObjectIdentifier(vm))
        case let .accountChangeCity(vm):
            hasher.combine("accountChangeCity")
            hasher.combine(ObjectIdentifier(vm))
        case let .accountChangeAddress1(vm):
            hasher.combine("accountChangeAddress1")
            hasher.combine(ObjectIdentifier(vm))
        case let .accountChangeAddress2(vm):
            hasher.combine("accountChangeAddress2")
            hasher.combine(ObjectIdentifier(vm))
        case let .accountChangeEmail(vm):
            hasher.combine("accountChangeEmail")
            hasher.combine(ObjectIdentifier(vm))
        case let .accountChangePassword(vm):
            hasher.combine("accountChangePassword")
            hasher.combine(ObjectIdentifier(vm))
        case let .accountTwoFactorSettings(vm):
            hasher.combine("accountTwoFactorSettings")
            hasher.combine(ObjectIdentifier(vm))
        case let .accountTwoFactorQRCode(vm):
            hasher.combine("accountTwoFactorQRCode")
            hasher.combine(ObjectIdentifier(vm))
        case let .accountTwoFactorVerifyCode(vm):
            hasher.combine("accountTwoFactorVerifyCode")
            hasher.combine(ObjectIdentifier(vm))
        case let .accountKycVerification(vm):
            hasher.combine("accountKycVerification")
            hasher.combine(ObjectIdentifier(vm))
        case let .accountKycAddressForm(vm):
            hasher.combine("accountKycAddressForm")
            hasher.combine(ObjectIdentifier(vm))
        case let .accountEditAvatar(vm):
            hasher.combine("accountEditAvatar")
            hasher.combine(ObjectIdentifier(vm))
        case let .cryptoWalletDetail(vm):
            hasher.combine("cryptoWalletDetail")
            hasher.combine(ObjectIdentifier(vm))
        }
    }
}

