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
import LocalAuthentication

@MainActor
final class AccountFlowViewModel: ObservableObject {
    @Published var user: UserResponse
    @Published var selectedLanguage: String
    @Published var showDisableTwoFactorConfirm = false
    @Published var showDisableFaceIdConfirm = false
    @Published var isFaceIdEnabled: Bool
    @Published private(set) var isFaceIdEnabling: Bool = false
    @Published var showLogoutConfirm = false
    @Published var timeZone: String = TimeZone.current.identifier
    @Published private var avatarCacheBuster: String = "0"

    private static let faceIdEnabledKey = "faceIdEnabled"
    private let api: APIManagerProtocol
    
    init(user: UserResponse, api: APIManagerProtocol, selectedLanguage: String = "ENG") {
            self.user = user
            self.api = api
            self.selectedLanguage = selectedLanguage
            self.isFaceIdEnabled = UserDefaults.standard.object(forKey: Self.faceIdEnabledKey) as? Bool ?? false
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
        if isKycTier1Passed, isKycTier2Passed {
            return .verified
        }
        return .notPassed
    }

    /// Tier 1: address OR identity verified (from user.verification or top-level user)
    var isKycTier1Passed: Bool {
        let v = user.verification
        let address = v?.isAddressVerified ?? user.isAddressVerified ?? false
        let identity = v?.isIdentityVerified ?? user.isIdentityVerified ?? false
        return address || identity
    }

    /// Tier 2: sub verified (from user.verification or top-level user)
    var isKycTier2Passed: Bool {
        let v = user.verification
        return v?.isSubVerified ?? user.isSubVerified ?? false
    }

    // MARK: - Update Functions

    func updateName(firstName: String, lastName: String) {
        let normalizedFirst = firstName.trimmingCharacters(in: .whitespacesAndNewlines).ensuringLeadingCapitalLetter()
        let normalizedLast = lastName.trimmingCharacters(in: .whitespacesAndNewlines).ensuringLeadingCapitalLetter()
        user.firstName = normalizedFirst
        user.lastName = normalizedLast
        user.fullName = "\(normalizedFirst) \(normalizedLast)"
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
        isFaceIdEnabled = value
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
            Task { await enableFaceIdIfPossible() }
            return
        }
        
        showDisableFaceIdConfirm = true
    }

    func confirmDisableFaceId() {
        setFaceIdEnabled(false)
        showDisableFaceIdConfirm = false
    }

    func cancelDisableFaceId() {
        showDisableFaceIdConfirm = false
    }

    private func enableFaceIdIfPossible() async {
        guard !isFaceIdEnabling else { return }
        isFaceIdEnabling = true
        defer { isFaceIdEnabling = false }
        
        let context = LAContext()
        var error: NSError?
        guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) else {
            ToastManager.shared.show(type: .error, message: "Face ID is not available on this device.")
            setFaceIdEnabled(false)
            return
        }
        
        let reason = "Enable Face ID to protect your account"
        let success = await withCheckedContinuation { cont in
            context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: reason) { ok, _ in
                cont.resume(returning: ok)
            }
        }
        
        if success {
            setFaceIdEnabled(true)
            ToastManager.shared.show(type: .success, message: "Face ID enabled.")
        } else {
            setFaceIdEnabled(false)
            ToastManager.shared.show(type: .error, message: "Face ID setup was cancelled.")
        }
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
                if let uploadData = response.data, uploadData.picture != nil || uploadData.pictureThumb != nil {
                    user.picture = uploadData.picture
                    user.pictureThumb = uploadData.pictureThumb
                    bumpAvatarCacheBuster()
                    return response.message
                }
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
        if let uploadData = response.data, uploadData.picture != nil || uploadData.pictureThumb != nil {
            user.picture = uploadData.picture
            user.pictureThumb = uploadData.pictureThumb
            bumpAvatarCacheBuster()
            return response.message
        }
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

        func formatPhoneForBackend(_ raw: String, countryPhoneCode: Int?) -> String? {
            let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmed.isEmpty else { return nil }
            
            if trimmed.hasPrefix("+") {
                let digits = normalizePhoneDigits(trimmed)
                guard !digits.isEmpty else { return nil }
                return "+" + digits
            }
            
            let digits = normalizePhoneDigits(trimmed)
            guard !digits.isEmpty else { return nil }
            
            // Prefer Swagger-style E.164 if we know country phone code.
            if let code = countryPhoneCode {
                let codeString = String(code)
                if digits.hasPrefix(codeString) {
                    return "+" + digits
                } else {
                    return "+" + codeString + digits
                }
            }
            
            // Fallback: digits-only (some backends accept it).
            return digits
        }

        func isValidPhoneDigits(_ digits: String) -> Bool {
            // Backend accepts digits-only phone like "22222222222" (11 digits).
            // Keep this intentionally permissive to cover most real-world cases.
            (10...15).contains(digits.count)
        }

        let countryPhoneCode = profile?.country?.phoneCode
        let storedPhoneRaw = user.phone ?? ""
        let storedDigits = normalizePhoneDigits(storedPhoneRaw)
        let currentPhoneDigits = storedDigits
        
        let phoneToSend: String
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
            phoneToSend = formatPhoneForBackend(phone, countryPhoneCode: countryPhoneCode) ?? newDigits
        } else {
            // Requirement: even unchanged fields must be sent.
            guard !currentPhoneDigits.isEmpty else {
                ToastManager.shared.show(type: .error, message: "Phone number is required.")
                return false
            }
            guard isValidPhoneDigits(currentPhoneDigits) else {
                ToastManager.shared.show(type: .error, message: "Enter a valid phone number (10–15 digits).")
                return false
            }
            // Send the stored format if possible (to match backend expectations), otherwise format it.
            phoneToSend = formatPhoneForBackend(storedPhoneRaw, countryPhoneCode: countryPhoneCode) ?? currentPhoneDigits
        }

        guard let resolvedCountryId = (countryId ?? profile?.country?.id) else {
            ToastManager.shared.show(type: .error, message: "Country is required.")
            return false
        }

        let firstNameToSend = (firstName ?? user.firstName ?? "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .ensuringLeadingCapitalLetter()
        let lastNameToSend = (lastName ?? user.lastName ?? "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .ensuringLeadingCapitalLetter()

        var request = UpdatePersonalInformationRequest(
            firstName: firstNameToSend,
            lastName: lastNameToSend,
            phone: phoneToSend,
            countryId: resolvedCountryId,
            // Backend validation requires these keys to be present
            state: state ?? profile?.state ?? "",
            city: city ?? profile?.city ?? "",
            address1: address1 ?? profile?.address1 ?? "",
            address2: address2 ?? profile?.address2 ?? "",
            zipCode: zipCode ?? profile?.zipCode ?? ""
        )

        do {
            if shouldUseAddressEndpoint {
                func resolveAddressRequiredField(newValue: String?, currentValue: String?) -> String {
                    let candidate = (newValue ?? currentValue ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
                    // Backend rejects empty strings (often converted to null). Use "-" which matches UI placeholder.
                    return candidate.isEmpty ? "-" : candidate
                }

                func resolveAddressOptionalField(newValue: String?, currentValue: String?) -> String {
                    (newValue ?? currentValue ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
                }

                let resolvedState = resolveAddressRequiredField(newValue: state, currentValue: profile?.state)
                let resolvedCity = resolveAddressRequiredField(newValue: city, currentValue: profile?.city)
                let resolvedAddress1 = resolveAddressRequiredField(newValue: address1, currentValue: profile?.address1)
                let resolvedZipCode = resolveAddressRequiredField(newValue: zipCode, currentValue: profile?.zipCode)
                let resolvedAddress2 = resolveAddressOptionalField(newValue: address2, currentValue: profile?.address2)

                let addressRequest = UpdateAddressRequest(
                    countryId: resolvedCountryId,
                    state: resolvedState,
                    city: resolvedCity,
                    address1: resolvedAddress1,
                    address2: resolvedAddress2,
                    zipCode: resolvedZipCode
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
                // Workaround: backend may reject unchanged phone as "already taken".
                // We still send full payload first (per requirement), then retry once without `phone`.
                if let apiError = error as? APIError,
                   apiError.errorMessage.localizedCaseInsensitiveContains("phone"),
                   apiError.errorMessage.localizedCaseInsensitiveContains("already been taken") {
                    let sentDigits = normalizePhoneDigits(phoneToSend)
                    let isUnchanged = phone == nil || (sentDigits == currentPhoneDigits && !currentPhoneDigits.isEmpty)
                    if isUnchanged {
                        request.omitPhone = true
                        let response = try await api.updatePersonalInformation(request)
                        let refreshed = try? await api.getUser()
                        await MainActor.run {
                            if let refreshed {
                                self.user = refreshed.data
                            }
                            ToastManager.shared.show(type: .success, message: response.data.message)
                        }
                        return true
                    }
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
