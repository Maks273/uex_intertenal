//
//  AccountFlowViewModel.swift
//  UEXiOS
//
//  Created by Maks Paidych on 2026-01-30.
//

import Combine
import Foundation

@MainActor
final class AccountFlowViewModel: ObservableObject {
    @Published var profile: AccountProfile
    @Published var information: AccountInformation
    @Published var selectedLanguage: String
    @Published var showDisableTwoFactorConfirm = false
    @Published var showDisableFaceIdConfirm = false
    @Published var showLogoutConfirm = false
    private static let faceIdEnabledKey = "faceIdEnabled"

    init(profile: AccountProfile, information: AccountInformation, selectedLanguage: String) {
        self.profile = profile
        self.information = information
        self.selectedLanguage = selectedLanguage
        if let storedValue = UserDefaults.standard.object(forKey: Self.faceIdEnabledKey) as? Bool {
            self.profile.isFaceIdEnabled = storedValue
        }
    }

    func updateName(firstName: String, lastName: String) {
        information.firstName = firstName
        information.lastName = lastName
        profile.fullName = information.fullName
    }

    func updatePhone(_ value: String) {
        information.phone = value
    }

    func updateTimeZone(_ value: String) {
        information.timeZone = value
    }

    func updateCountry(_ value: String) {
        information.country = value
    }

    func updateState(_ value: String) {
        information.state = value
    }

    func updateCity(_ value: String) {
        information.city = value
    }

    func updateAddress1(_ value: String) {
        information.address1 = value
    }

    func updateAddress2(_ value: String) {
        information.address2 = value
    }

    func setTwoFactorEnabled(_ value: Bool) {
        profile.isTwoFactorEnabled = value
    }

    func setFaceIdEnabled(_ value: Bool) {
        profile.isFaceIdEnabled = value
        UserDefaults.standard.set(value, forKey: Self.faceIdEnabledKey)
    }

    func requestTwoFactorToggleChange(_ value: Bool) {
        if value {
            profile.isTwoFactorEnabled = true
        } else {
            showDisableTwoFactorConfirm = true
        }
    }

    func confirmDisableTwoFactor() {
        profile.isTwoFactorEnabled = false
        showDisableTwoFactorConfirm = false
    }

    func cancelDisableTwoFactor() {
        showDisableTwoFactorConfirm = false
    }

    func requestFaceIdToggleChange(_ value: Bool) {
        if value {
            profile.isFaceIdEnabled = true
            UserDefaults.standard.set(true, forKey: Self.faceIdEnabledKey)
        } else {
            showDisableFaceIdConfirm = true
        }
    }

    func confirmDisableFaceId() {
        profile.isFaceIdEnabled = false
        UserDefaults.standard.set(false, forKey: Self.faceIdEnabledKey)
        showDisableFaceIdConfirm = false
    }

    func cancelDisableFaceId() {
        showDisableFaceIdConfirm = false
    }

    func requestLogoutConfirmation() {
        showLogoutConfirm = true
    }

    func cancelLogoutConfirmation() {
        showLogoutConfirm = false
    }

}

extension AccountFlowViewModel {
    static func mockNewUser() -> AccountFlowViewModel {
        AccountFlowViewModel(
            profile: AccountProfile(
                fullName: "Alexandr Jonsonson",
                accountId: "ID 11234346636",
                email: "alexandr@example.com",
                kycStatus: .notPassed,
                isTwoFactorEnabled: false,
                isFaceIdEnabled: false
            ),
            information: AccountInformation(
                firstName: "Alexandr",
                lastName: "Jonsonson",
                phone: "+1 201 555 1234",
                timeZone: "Eastern Standard Time, EST",
                country: "United States",
                state: "Michigan",
                city: "Detroit",
                address1: "—",
                address2: "—"
            ),
            selectedLanguage: "ENG"
        )
    }

    static func mockVerified() -> AccountFlowViewModel {
        let viewModel = AccountFlowViewModel.mockNewUser()
        viewModel.profile.kycStatus = .verified
        viewModel.profile.isTwoFactorEnabled = false
        viewModel.profile.isFaceIdEnabled = false
        return viewModel
    }
}
