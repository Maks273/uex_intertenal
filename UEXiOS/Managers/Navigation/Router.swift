//
//  Router.swift
//  DeepLock
//
//  Created by Maks Paidych on 17.10.2025.
//

import Combine
import SwiftUI
import UIKit

@MainActor
final class Router: ObservableObject {
//    @Published var selectedTab: Tab = .vpn
    @Published var globalPath = NavigationPath()
    
    @Published var vpnPath = NavigationPath()
    @Published var sosPath = NavigationPath()
    @Published var breachMonitoringPath = NavigationPath()
    @Published var morePath = NavigationPath()
    
    var windowManager: WindowManager?
    
    func push(_ route: AppRoute) {
        globalPath.append(route)
//        switch selectedTab {
//        case .vpn: vpnPath.append(route)
//        case .sos: sosPath.append(route)
//        case .breachMonitoring: breachMonitoringPath.append(route)
//        case .more: morePath.append(route)
//        }
    }
    
    func globalPush(_ route: AppRoute) {
        globalPath.append(route)
    }
    
    func pop() {
        if !globalPath.isEmpty {
            globalPath.removeLast()
        }
        
//        switch selectedTab {
//        case .vpn:
//            if !vpnPath.isEmpty { vpnPath.removeLast() }
//        case .sos:
//            if !sosPath.isEmpty { sosPath.removeLast() }
//        case .breachMonitoring:
//            if !breachMonitoringPath.isEmpty { breachMonitoringPath.removeLast() }
//        case .more:
//            if !morePath.isEmpty { morePath.removeLast() }
//        }
    }

    func pop(count: Int) {
        guard count > 0, !globalPath.isEmpty else { return }
        let removeCount = min(count, globalPath.count)
        globalPath.removeLast(removeCount)
    }
    
    func popToRoot() {
        if !globalPath.isEmpty {
            globalPath.removeLast(globalPath.count)
            return
        }
        
//        switch selectedTab {
//        case .vpn:
//            vpnPath.removeLast(vpnPath.count)
//        case .sos:
//            sosPath.removeLast(sosPath.count)
//        case .breachMonitoring:
//            breachMonitoringPath.removeLast(breachMonitoringPath.count)
//        case .more:
//            morePath.removeLast(morePath.count)
//        }
    }
    
    /// Builds the view for each route. Keep in sync with AppRoute cases (exhaustive switch).
    @ViewBuilder
    func view(for route: AppRoute) -> some View {
        switch route {
        case .launch(let api):
            LaunchView(api: api)
        case .signUpStep1(let signUpViewModel):
            SignUpStep1View(viewModel: signUpViewModel)
        case .signUpStep2(let signUpViewModel):
            SignUpStep2View(viewModel: signUpViewModel)
        case .confirmEmail(let confirmEmailViewModel):
            ConfirmEmailView(viewModel: confirmEmailViewModel)
        case .login(let loginViewModel, let openedFromEmailConfirmation):
            LoginView(viewModel: loginViewModel, openedFromEmailConfirmation: openedFromEmailConfirmation)
        case .forgotPassword(let forgotPasswordViewModel):
            ForgotPasswordView(viewModel: forgotPasswordViewModel)
        case .forgotPasswordEmailSent(let forgotPasswordViewModel):
            ForgotPasswordEmailSentView(viewModel: forgotPasswordViewModel)
        case .securityVerification(let securityVerificationViewModel):
            SecurityVerificationView(viewModel: securityVerificationViewModel)
        case .dashboard(let dashboardPasswordViewModel):
            DashboardView(viewModel: dashboardPasswordViewModel)
        case .loggedIn(let loggedInViewModel):
            if let windowManager = windowManager {
                LoggedInView(viewModel: LoggedInViewModel(api: loggedInViewModel.api, windowManager: windowManager))
            } else {
                LoggedInView(viewModel: loggedInViewModel)
            }
        case .notifications(let notificationsViewModel):
            NotificationsView(viewModel: notificationsViewModel)
        case .exchange(let exchangeViewModel):
            ExchangeCreateView(viewModel: exchangeViewModel)
        case .exchangeCreate(let exchangeViewModel):
            ExchangeCreateView(viewModel: exchangeViewModel)
        case .exchangeConfirm(let exchangeViewModel):
            ExchangeConfirmView(viewModel: exchangeViewModel)
        case .exchangeComplete(let exchangeViewModel):
            ExchangeCompleteScreen(viewModel: exchangeViewModel)
        case .receiveCryptoStep1(let receiveCryptoViewModel):
            ReceiveCryptoStep1View(viewModel: receiveCryptoViewModel)
        case .receiveCryptoStep2(let receiveCryptoViewModel):
            ReceiveCryptoStep2View(viewModel: receiveCryptoViewModel)
        case .receiveCryptoStep3(let receiveCryptoViewModel):
            ReceiveCryptoStep3View(viewModel: receiveCryptoViewModel)
        case .sendCryptoSelectCrypto(let sendCryptoViewModel):
            SendCryptoSelectCryptoView(viewModel: sendCryptoViewModel)
        case .sendCryptoSelectNetwork(let sendCryptoViewModel):
            SendCryptoSelectNetworkView(viewModel: sendCryptoViewModel)
        case .sendCryptoForm(let sendCryptoViewModel):
            SendCryptoFormView(viewModel: sendCryptoViewModel)
        case .sendCryptoConfirm(let sendCryptoViewModel):
            SendCryptoConfirmView(viewModel: sendCryptoViewModel)
        case .sendCryptoComplete(let sendCryptoViewModel):
            SendCryptoCompleteScreen(viewModel: sendCryptoViewModel)
        case .sendCryptoSelectAddress(let sendCryptoViewModel):
            SendCryptoSelectAddressView(viewModel: sendCryptoViewModel)
        case .withdrawCashStart(let withdrawCashViewModel):
            WithdrawCashView(viewModel: withdrawCashViewModel)
        case .withdrawCashConfirm(let withdrawCashViewModel):
            WithdrawCashConfirmView(viewModel: withdrawCashViewModel)
        case .withdrawCashComplete(let withdrawCashViewModel):
            WithdrawCashCompleteView(viewModel: withdrawCashViewModel)
        case .withdrawCashSelectCurrency(let withdrawCashViewModel):
            WithdrawSelectCurrencyView(viewModel: withdrawCashViewModel)
        case .withdrawCashSelectPaymentMethod(let withdrawCashViewModel):
            WithdrawSelectPaymentMethodView(viewModel: withdrawCashViewModel)
        case .depositWebView:
            DepositWebView()
        case .sendCryptoWebView(let path):
            SendCryptoWebView(path: path)
        case .depositCashStart(let depositCashViewModel):
            DepositCashView(viewModel: depositCashViewModel)
        case .depositCashConfirm(let depositCashViewModel):
            DepositCashConfirmView(viewModel: depositCashViewModel)
        case .depositCashComplete(let depositCashViewModel):
            DepositCashCompleteView(viewModel: depositCashViewModel)
        case .depositCashSelectCurrency(let depositCashViewModel):
            DepositSelectCurrencyView(viewModel: depositCashViewModel, mode: .currency)
        case .depositCashSelectTransferType(let depositCashViewModel):
            DepositSelectCurrencyView(viewModel: depositCashViewModel, mode: .transferType)
        case .depositCashSelectPaymentMethod(let depositCashViewModel):
            DepositSelectPaymentMethodView(viewModel: depositCashViewModel)
        case .buyCrypto(let buyCryptoViewModel):
            BuyCryptoView(viewModel: buyCryptoViewModel)
        case .buyCryptoConfirm(let buyCryptoViewModel):
            ConfirmPurchaseView(viewModel: buyCryptoViewModel)
        case .withdrawalSettings(let withdrawalSettingsViewModel):
            WithdrawalSettingsView(viewModel: withdrawalSettingsViewModel)
        case .withdrawalSettingsAdd(let withdrawalSettingsViewModel):
            AddPaymentMethodView(viewModel: withdrawalSettingsViewModel)
        case .withdrawalSettingsEdit(let withdrawalSettingsViewModel):
            EditPaymentMethodView(viewModel: withdrawalSettingsViewModel)
        case .withdrawalSettingsSelectType(let withdrawalSettingsViewModel):
            ChooseWithdrawalTypeView(viewModel: withdrawalSettingsViewModel)
        case .withdrawalSettingsSelectCountry(let withdrawalSettingsViewModel):
            ChooseCountryView(viewModel: withdrawalSettingsViewModel)
        case .accountInformation(let accountViewModel):
            AccountInformationView(viewModel: accountViewModel)
        case .accountChangeName(let accountViewModel):
            ChangeNameView(viewModel: accountViewModel)
        case .accountChangePhone(let accountViewModel):
            ChangePhoneView(viewModel: accountViewModel)
        case .accountChangeTimeZone(let accountViewModel):
            ChangeTimeZoneView(viewModel: accountViewModel)
        case .accountChangeCountry(let accountViewModel):
            AccountChooseCountryView(viewModel: accountViewModel)
        case .accountChangeState(let accountViewModel):
            ChangeStateView(viewModel: accountViewModel)
        case .accountChangeCity(let accountViewModel):
            ChangeCityView(viewModel: accountViewModel)
        case .accountChangeAddress1(let accountViewModel):
            ChangeAddressLineView(viewModel: accountViewModel, lineType: .line1)
        case .accountChangeAddress2(let accountViewModel):
            ChangeAddressLineView(viewModel: accountViewModel, lineType: .line2)
        case .accountChangeEmail(let viewModel):
            ChangeEmailView(viewModel: viewModel)
        case .accountChangePassword(let viewModel):
            ChangePasswordView(viewModel: viewModel)
        case .accountTwoFactorSettings(let viewModel):
            TwoFactorSettingsView(viewModel: viewModel)
        case .accountTwoFactorQRCode(let viewModel):
            TwoFactorQRCodeView(viewModel: viewModel)
        case .accountTwoFactorVerifyCode(let viewModel):
            TwoFactorVerifyCodeView(viewModel: viewModel)
        case .accountKycVerification(let viewModel):
            KycVerificationView(viewModel: viewModel)
        case .accountKycAddressForm(let accountViewModel):
            KycAddressFormView(viewModel: accountViewModel)
        case .accountEditAvatar(let accountViewModel):
            EditAvatarView(viewModel: accountViewModel)
        case .cryptoWalletDetail(let viewModel):
            CryptoWalletDetailView(viewModel: viewModel)
        }
    }
    
}

extension UINavigationController {
    override open func viewDidLoad() { // TODO: use it
        super.viewDidLoad()
        interactivePopGestureRecognizer?.delegate = nil
    }
}
