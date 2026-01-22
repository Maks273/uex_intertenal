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
    case login(LoginViewModel, Bool)
    case forgotPassword(ForgotPasswordViewModel)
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

    static func == (lhs: AppRoute, rhs: AppRoute) -> Bool {
        switch (lhs, rhs) {
        case let (.signUpStep1(vm1), .signUpStep1(vm2)):
            return vm1 === vm2
        case let (.signUpStep2(vm1), .signUpStep2(vm2)):
            return vm1 === vm2
        case let (.login(vm1, _), .login(vm2, _)):
            return vm1 === vm2
        case let (.forgotPassword(vm1), .forgotPassword(vm2)):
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
        case let .login(vm, _):
            hasher.combine(ObjectIdentifier(vm))
        case let .forgotPassword(vm):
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
        default:
            break
        }
    }
}

