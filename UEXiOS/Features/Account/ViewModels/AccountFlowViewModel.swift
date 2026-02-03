//
//  AccountFlowViewModel.swift
//  UEXiOS
//
//  Created by Maks Paidych on 2026-01-30.
//

import Foundation
import Combine
import UIKit
import _PhotosUI_SwiftUI

@MainActor
final class AccountFlowViewModel: ObservableObject {
    @Published var user: UserResponse
    @Published var selectedLanguage: String
    @Published var showDisableTwoFactorConfirm = false
    @Published var showDisableFaceIdConfirm = false
    @Published var showLogoutConfirm = false
    @Published var timeZone: String = TimeZone.current.identifier

    private static let faceIdEnabledKey = "faceIdEnabled"
    private let api: APIManagerProtocol
    
    init(user: UserResponse, api: APIManagerProtocol, selectedLanguage: String = "ENG") {
            self.user = user
            self.api = api
            self.selectedLanguage = selectedLanguage

            if let storedValue = UserDefaults.standard.object(forKey: Self.faceIdEnabledKey) as? Bool {
                self.user.profile?.is2faEnabled = storedValue
            }
        }

    var fullName: String {
        user.fullName ?? "\(user.firstName ?? "") \(user.lastName ?? "")"
    }

    var accountId: String {
        user.id.map { "100\($0)" } ?? ""
    }

    var profilePictureUrl: String? {
        guard let pictureThumb = user.pictureThumb else {
            print("AccountFlowViewModel: No pictureThumb available")
            return nil
        }
        
        print("AccountFlowViewModel: Original pictureThumb: \(pictureThumb)")
        
        let apiBaseUrl = Constants.environment == .DEBUG
            ? "https://api.stage-copr-qtech.site"
            : "https://api.uex.us"
        
        let webBaseUrl = Constants.environment == .DEBUG
            ? "https://stage-copr-qtech.site"
            : "https://uex.us"
        

        if pictureThumb.hasPrefix("http") {
            return pictureThumb
        }
        
        if pictureThumb.hasPrefix("/") {
            let apiUrl = apiBaseUrl + pictureThumb
            let webUrl = webBaseUrl + pictureThumb
            print("AccountFlowViewModel: API URL: \(apiUrl)")
            print("AccountFlowViewModel: Web URL: \(webUrl)")
            
            return apiUrl
        }
        
        return apiBaseUrl + "/uploads/user-profile/" + pictureThumb
    }

    var kycStatus: KYCStatus {
        if user.isAddressVerified == true,
           user.isIdentityVerified == true,
           user.isSubVerified == true {
            return .verified
        }
        return .notPassed
    }

    // MARK: - Update Functions

    func updateName(firstName: String, lastName: String) {
        user.firstName = firstName
        user.lastName = lastName
        user.fullName = "\(firstName) \(lastName)"
    }

    func updatePhone(_ value: String) {
        user.phone = value
    }

    func updateTimeZone(_ value: String) {
        user.profile?.defaultCurrency = value
    }

    func updateCountry(_ value: String) {
        if user.profile == nil { user.profile = UserProfile() }
        user.profile?.country?.name = value
    }

    func updateState(_ value: String) {
        if user.profile == nil { user.profile = UserProfile() }
        user.profile?.state = value
    }

    func updateCity(_ value: String) {
        if user.profile == nil { user.profile = UserProfile() }
        user.profile?.city = value
    }

    func updateAddress1(_ value: String) {
        if user.profile == nil { user.profile = UserProfile() }
        user.profile?.address1 = value
    }

    func updateAddress2(_ value: String) {
        if user.profile == nil { user.profile = UserProfile() }
        user.profile?.address2 = value
    }

    func setTwoFactorEnabled(_ value: Bool) {
        if user.profile == nil { user.profile = UserProfile() }
        user.profile?.is2faEnabled = value
    }

    func setFaceIdEnabled(_ value: Bool) {
        UserDefaults.standard.set(value, forKey: Self.faceIdEnabledKey)
    }

    func requestTwoFactorToggleChange(_ value: Bool) {
        if value {
            setTwoFactorEnabled(true)
        } else {
            showDisableTwoFactorConfirm = true
        }
    }

    func confirmDisableTwoFactor() {
        setTwoFactorEnabled(false)
        showDisableTwoFactorConfirm = false
    }

    func cancelDisableTwoFactor() {
        showDisableTwoFactorConfirm = false
    }

    func requestFaceIdToggleChange(_ value: Bool) {
        if value {
            setFaceIdEnabled(true)
        } else {
            showDisableFaceIdConfirm = true
        }
    }

    func confirmDisableFaceId() {
        setFaceIdEnabled(false)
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
    
    func copyAddress() {
        UIPasteboard.general.string = accountId
        ToastManager.shared.show(type: .success, message: "Address copied to clipboard")
    }
    
    func uploadProfileImage(item: PhotosPickerItem) async {
        do {
            if let data = try await item.loadTransferable(type: Data.self) {
                let url = try await api.uploadProfileImage(data)
                await MainActor.run {
                    user.pictureThumb = url
                    ToastManager.shared.show(type: .success, message: "Profile image updated!")
                }
            }
        } catch {
            await MainActor.run {
                ToastManager.shared.show(type: .error, message: "Upload failed: \(error.localizedDescription)")
                print(error.localizedDescription)
            }
        }
    }
    
    func uploadProfileImage(data: Data) async {
        do {
            let url = try await api.uploadProfileImage(data)
            await MainActor.run {
                user.pictureThumb = url
                ToastManager.shared.show(type: .success, message: "Profile image updated!")
            }
        } catch {
            await MainActor.run {
                ToastManager.shared.show(type: .error, message: "Upload failed: \(error.localizedDescription)")
                print(error.localizedDescription)
            }
        }
    }

}
