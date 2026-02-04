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
    @Published private var avatarCacheBuster: String = "0"

    private static let faceIdEnabledKey = "faceIdEnabled"
    private let api: APIManagerProtocol
    
    init(user: UserResponse, api: APIManagerProtocol, selectedLanguage: String = "ENG") {
            self.user = user
            self.api = api
            self.selectedLanguage = selectedLanguage

            if let storedValue = UserDefaults.standard.object(forKey: Self.faceIdEnabledKey) as? Bool {
                // Face ID flag is stored separately from 2FA
                // (UI reads it from UserDefaults, but we keep a single source of truth here too)
                // Nothing to map into `user` object.
                _ = storedValue
            }
        }

    var fullName: String {
        let direct = user.fullName?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        if !direct.isEmpty { return direct }
        let combined = "\(user.firstName ?? "") \(user.lastName ?? "")"
            .trimmingCharacters(in: .whitespacesAndNewlines)
        return combined
    }

    var accountId: String {
        user.id.map { "100\($0)" } ?? ""
    }

    var profilePictureUrl: String? {
        guard let picturePath = (user.pictureThumb?.isEmpty == false ? user.pictureThumb : user.picture),
              !picturePath.isEmpty else {
            return nil
        }
        
        let apiBaseUrl = Constants.environment == .DEBUG
            ? "https://api.stage-copr-qtech.site"
            : "https://api.uex.us"

        if picturePath.hasPrefix("http") {
            return appendCacheBuster(to: picturePath)
        }
        
        if picturePath.hasPrefix("/") {
            return appendCacheBuster(to: apiBaseUrl + picturePath)
        }
        
        return appendCacheBuster(to: apiBaseUrl + "/uploads/user-profile/" + picturePath)
    }

    private func appendCacheBuster(to urlString: String) -> String {
        guard let url = URL(string: urlString),
              var components = URLComponents(url: url, resolvingAgainstBaseURL: false) else {
            return urlString
        }
        var items = components.queryItems ?? []
        items.removeAll { $0.name == "v" }
        items.append(URLQueryItem(name: "v", value: avatarCacheBuster))
        components.queryItems = items
        return components.url?.absoluteString ?? urlString
    }

    private func bumpAvatarCacheBuster() {
        avatarCacheBuster = String(Int(Date().timeIntervalSince1970))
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
        timeZone = value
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

    func fetchAvailableCountries() async -> [CountryResponse] {
        do {
            return try await api.getCountries().data
        } catch {
            await MainActor.run {
                let apiMessage = (error as? APIError)?.errorMessage
                ToastManager.shared.show(type: .error, message: apiMessage ?? error.localizedDescription)
            }
            return []
        }
    }
    
    func uploadProfileImage(item: PhotosPickerItem) async throws -> String {
        do {
            if let data = try await item.loadTransferable(type: Data.self) {
                // Try to preserve original filename (if available).
                let url = try? await item.loadTransferable(type: URL.self)
                let baseName = url?.deletingPathExtension().lastPathComponent.trimmingCharacters(in: .whitespacesAndNewlines)
                let safeBase = (baseName?.isEmpty == false) ? baseName! : "photo-\(Int(Date().timeIntervalSince1970))"
                let fileName = safeBase + ".jpg"

                let response = try await api.uploadProfileImage(data, fileName: fileName, mimeType: "image/jpeg")
                // Always refresh user and set avatar from `/users`.
                let refreshed = try await api.getUser()
                self.user = refreshed.data
                bumpAvatarCacheBuster()
                return response.message
            }
            throw APIError.cannotDecode
        } catch {
            throw error
        }
    }
    
    func uploadProfileImage(data: Data, fileName: String) async throws -> String {
        let response = try await api.uploadProfileImage(data, fileName: fileName, mimeType: "image/jpeg")
        // Always refresh user and set avatar from `/users`.
        let refreshed = try await api.getUser()
        self.user = refreshed.data
        bumpAvatarCacheBuster()
        return response.message
    }

    @discardableResult
    func savePersonalInformation(
        firstName: String? = nil,
        lastName: String? = nil,
        phone: String? = nil,
        countryId: Int? = nil,
        state: String? = nil,
        city: String? = nil,
        address1: String? = nil,
        address2: String? = nil,
        zipCode: String? = nil
    ) async -> Bool {
        let profile = user.profile

        func normalizePhoneDigits(_ raw: String) -> String {
            raw.filter(\.isNumber)
        }

        func isValidPhoneDigits(_ digits: String) -> Bool {
            // Backend accepts digits-only phone like "22222222222" (11 digits).
            // Keep this intentionally permissive to cover most real-world cases.
            (10...15).contains(digits.count)
        }

        let currentPhoneDigits = normalizePhoneDigits(user.phone ?? "")
        var phoneToSend: String?
        let shouldUseAddressEndpoint = firstName == nil && lastName == nil && phone == nil

        if let phone {
            let newDigits = normalizePhoneDigits(phone)
            guard !newDigits.isEmpty else {
                ToastManager.shared.show(type: .error, message: "Phone number can't be empty.")
                return false
            }
            guard isValidPhoneDigits(newDigits) else {
                ToastManager.shared.show(type: .error, message: "Enter a valid phone number (10–15 digits).")
                return false
            }

            // Work around backend unique validation bug:
            // if the user didn't actually change the phone, omit it from payload.
            if newDigits != currentPhoneDigits || currentPhoneDigits.isEmpty {
                phoneToSend = newDigits
            } else {
                phoneToSend = nil
            }
        } else {
            // When editing other fields (country/state/city/etc), omit phone to avoid backend
            // incorrectly failing uniqueness validation for the current user's own phone.
            phoneToSend = nil
        }

        let request = UpdatePersonalInformationRequest(
            firstName: firstName ?? user.firstName ?? "",
            lastName: lastName ?? user.lastName ?? "",
            phone: phoneToSend,
            countryId: countryId ?? profile?.country?.id,
            // Backend validation requires these keys to be present
            state: state ?? profile?.state ?? "",
            city: city ?? profile?.city ?? "",
            address1: address1 ?? profile?.address1 ?? "",
            address2: address2 ?? profile?.address2 ?? "",
            zipCode: zipCode ?? profile?.zipCode ?? ""
        )

        do {
            if shouldUseAddressEndpoint {
                let addressRequest = UpdateAddressRequest(
                    countryId: countryId ?? profile?.country?.id,
                    state: state ?? profile?.state ?? "",
                    city: city ?? profile?.city ?? "",
                    address1: address1 ?? profile?.address1 ?? "",
                    address2: address2 ?? profile?.address2 ?? "",
                    zipCode: zipCode ?? profile?.zipCode ?? ""
                )
                let response = try await api.updateAddress(addressRequest)
                let refreshed = try? await api.getUser()
                await MainActor.run {
                    if let refreshed {
                        self.user = refreshed.data
                    }
                    ToastManager.shared.show(type: .success, message: response.data.message)
                }
                return true
            }

            do {
                let response = try await api.updatePersonalInformation(request)
                let refreshed = try? await api.getUser()
                await MainActor.run {
                    if let refreshed {
                        self.user = refreshed.data
                    }
                    ToastManager.shared.show(type: .success, message: response.data.message)
                }
                return true
            } catch {
                // Fallback: if backend truly requires phone, retry once with current value.
                if phoneToSend == nil,
                   let apiError = error as? APIError,
                   apiError.errorMessage.localizedCaseInsensitiveContains("phone"),
                   apiError.errorMessage.localizedCaseInsensitiveContains("required"),
                   !currentPhoneDigits.isEmpty {
                    var retry = request
                    retry.phone = currentPhoneDigits
                    let response = try await api.updatePersonalInformation(retry)
                    let refreshed = try? await api.getUser()
                    await MainActor.run {
                        if let refreshed {
                            self.user = refreshed.data
                        }
                        ToastManager.shared.show(type: .success, message: response.data.message)
                    }
                    return true
                }
                throw error
            }
        } catch {
            await MainActor.run {
                let apiMessage = (error as? APIError)?.errorMessage
                ToastManager.shared.show(type: .error, message: apiMessage ?? error.localizedDescription)
            }
            return false
        }
    }

    @discardableResult
    func savePersonalInformation() async -> Bool {
        await savePersonalInformation(
            firstName: nil,
            lastName: nil,
            phone: nil,
            countryId: nil,
            state: nil,
            city: nil,
            address1: nil,
            address2: nil,
            zipCode: nil
        )
    }

}
