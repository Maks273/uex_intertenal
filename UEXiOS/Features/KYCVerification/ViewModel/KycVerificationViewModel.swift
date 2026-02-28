//
//  KycVerificationViewModel.swift
//  UEXiOS
//
//  Created by Maks Paidych on 2026-01-30.
//

import Combine
import Foundation
import AVFoundation
import UIKit

enum KycDocKind {
    case identity
    case address
}

enum KycFileSourceOption: CaseIterable, Identifiable {
    case fileManager
    case camera
    case gallery

    var id: String {
        switch self {
        case .fileManager: return "fileManager"
        case .camera: return "camera"
        case .gallery: return "gallery"
        }
    }

    var title: String {
        switch self {
        case .fileManager: return "File manager"
        case .camera: return "Camera"
        case .gallery: return "Gallery"
        }
    }
}

enum KycIdentityTypeOption: CaseIterable, Identifiable {
    case nationalId
    case drivingLicense
    case passport

    var id: String { apiValue }

    var title: String {
        switch self {
        case .nationalId: return "National ID"
        case .drivingLicense: return "Driving License"
        case .passport: return "Passport"
        }
    }

    var apiValue: String {
        switch self {
        case .nationalId: return "national_id"
        case .drivingLicense: return "driving_license"
        case .passport: return "passport"
        }
    }

    static func fromApiValue(_ raw: String?) -> KycIdentityTypeOption? {
        let v = (raw ?? "").lowercased()
        if v.contains("passport") { return .passport }
        if v.contains("driving") { return .drivingLicense }
        if v.contains("national") { return .nationalId }
        return nil
    }
}

enum KycTab: String, CaseIterable, Identifiable {
    case identity
    case address
    case tier2

    var id: String { rawValue }

    var title: String {
        switch self {
        case .identity:
            return "Tier 1 (Identity)"
        case .address:
            return "Tier 1 (Address)"
        case .tier2:
            return "Tier 2"
        }
    }
}

enum KycVerificationState {
    case form
    case pending
    case verified
    case rejected
}

@MainActor
final class KycVerificationViewModel: ObservableObject {
    let api: APIManagerProtocol
    let userVerification: UserVerification?

    @Published var selectedTab: KycTab
    @Published private(set) var identityState: KycVerificationState
    @Published var addressState: KycVerificationState

    @Published var identityType: String
    @Published var identityNumber: String
    @Published var identityFileName: String
    @Published var addressFileName: String

    @Published var identityFile: KycUploadFile?
    @Published var addressFile: KycUploadFile?

    @Published var showFileSourcePicker: Bool = false
    @Published var pendingFileKind: KycDocKind? = nil
    @Published var showDocumentPicker: Bool = false
    @Published var showCameraPicker: Bool = false
    @Published var showGalleryPicker: Bool = false
    @Published var showIdentityTypePicker: Bool = false
    @Published private(set) var isUploadingKycDocument: Bool = false

    private var pendingSourceToPresent: KycFileSourceOption?

    let rejectedReasons: [String]

    init(
        api: APIManagerProtocol,
        userVerification: UserVerification? = nil,
        selectedTab: KycTab = .identity,
        identityState: KycVerificationState = .form,
        addressState: KycVerificationState = .form,
        identityType: String = "National ID",
        identityNumber: String = "",
        identityFileName: String = "",
        addressFileName: String = "",
        rejectedReasons: [String] = [
            "The submitted data is incomplete or contains errors",
            "The documents do not match the provided information",
            "The document is invalid, expired, or unreadable",
            "The uploaded files are in the wrong format or are corrupted",
            "The provided information appears to belong to another person"
        ]
    ) {
        self.api = api
        self.userVerification = userVerification
        self.selectedTab = selectedTab
        self.identityState = identityState
        self.addressState = addressState
        self.identityType = identityType
        self.identityNumber = identityNumber
        self.identityFileName = identityFileName
        self.addressFileName = addressFileName
        self.rejectedReasons = rejectedReasons
        self.identityFile = nil
        self.addressFile = nil
        if let userVerification {
            if userVerification.isAddressVerified == true {
                self.addressState = .verified
            }
            if userVerification.isIdentityVerified == true {
                self.identityState = .verified
            }
        }
    }

    func presentIdentityTypePicker() {
        showIdentityTypePicker = true
    }

    func setIdentityTypeOption(_ option: KycIdentityTypeOption) {
        identityType = option.title
        showIdentityTypePicker = false
    }

    func presentFileSourcePicker(for kind: KycDocKind) {
        pendingFileKind = kind
        showFileSourcePicker = true
    }

    func chooseFileSource(_ source: KycFileSourceOption) {
        pendingSourceToPresent = source
        showFileSourcePicker = false
    }

    func presentPendingFileSourceIfAny() {
        guard showFileSourcePicker == false, let source = pendingSourceToPresent else { return }
        pendingSourceToPresent = nil
        
        switch source {
        case .fileManager:
            showDocumentPicker = true
        case .gallery:
            showGalleryPicker = true
        case .camera:
            presentCameraIfPossible()
        }
    }
    
    private func presentCameraIfPossible() {
#if targetEnvironment(simulator)
        ToastManager.shared.show(type: .error, message: "Camera is not supported in Simulator. Please use Gallery.")
        return
#endif
        guard UIImagePickerController.isSourceTypeAvailable(.camera) else {
            ToastManager.shared.show(type: .error, message: "Camera is not available on this device.")
            return
        }
        // Extra safety: some runtimes report camera available but fail to create a valid capture device/config.
        guard AVCaptureDevice.default(for: .video) != nil else {
            ToastManager.shared.show(type: .error, message: "Camera is not available on this device.")
            return
        }
        
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            showCameraPicker = true
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { granted in
                DispatchQueue.main.async {
                    if granted {
                        self.showCameraPicker = true
                    } else {
                        ToastManager.shared.show(type: .error, message: "Please allow Camera access in Settings.")
                    }
                }
            }
        case .denied, .restricted:
            ToastManager.shared.show(type: .error, message: "Please allow Camera access in Settings.")
        @unknown default:
            ToastManager.shared.show(type: .error, message: "Unable to access Camera.")
        }
    }

    func setPickedFile(_ file: KycUploadFile) {
        guard let kind = pendingFileKind else { return }
        switch kind {
        case .identity:
            identityFile = file
            identityFileName = file.fileName
        case .address:
            addressFile = file
            addressFileName = file.fileName
        }
        pendingFileKind = nil
    }

    func refreshKycStatuses() async {
        do {
            let response = try await api.getAllKycDocuments()
            await MainActor.run {
                self.applyDocuments(response.data)
            }
        } catch {
            let apiMessage = (error as? APIError)?.errorMessage
            ToastManager.shared.show(type: .error, message: apiMessage ?? error.localizedDescription)
        }
    }

    private func applyDocuments(_ docs: [KycDocumentResponse]) {
        func latest(for type: String) -> KycDocumentResponse? {
            let normalized = type.lowercased()
            let filtered = docs.filter {
                let vt = ($0.verificationType ?? "").lowercased()
                return vt == normalized || vt.contains(normalized)
            }
            return filtered.max { (a, b) in
                (a.backendId ?? -1) < (b.backendId ?? -1)
            } ?? filtered.last
        }

        let identity = latest(for: "identity")
        let address = latest(for: "address")

        if (self.userVerification?.isIdentityVerified ?? false) {
            identityState = .verified
        } else {
            if let identity {
                if let option = KycIdentityTypeOption.fromApiValue(identity.identityType) {
                    identityType = option.title
                } else if let raw = identity.identityType, !raw.isEmpty {
                    identityType = raw
                }
                identityNumber = identity.identityNumber ?? identityNumber
                identityFileName = identity.originalname ?? identity.filename ?? identityFileName
                identityState = mapState(identity.status)
            } else {
                identityState = .form
            }
        }

        if (self.userVerification?.isAddressVerified ?? false) {
            addressState = .verified
        } else {
            if let address {
                addressFileName = address.originalname ?? address.filename ?? addressFileName
                addressState = mapState(address.status)
            } else {
                addressState = .form
            }
        }
    }

    private func mapState(_ status: String?) -> KycVerificationState {
        let s = (status ?? "").lowercased()
        if s.contains("pending") { return .pending }
        if s.contains("verified") || s.contains("approved") || s.contains("accepted") { return .verified }
        if s.contains("rejected") || s.contains("declined") { return .rejected }
        return .form
    }

    private var identityTypeApiValue: String {
        if let option = KycIdentityTypeOption.fromApiValue(identityType) { return option.apiValue }
        let s = identityType.lowercased()
        if s.contains("passport") { return "passport" }
        if s.contains("driving") { return "driving_license" }
        if s.contains("national") { return "national_id" }
        return "national_id"
    }

    func submitIdentity() async {
        guard let file = identityFile else {
            ToastManager.shared.show(type: .error, message: "Please add a document file.")
            return
        }
        isUploadingKycDocument = true
        defer { isUploadingKycDocument = false }
        do {
            let response = try await api.storeKycDocument(
                KycDocumentStoreRequest(
                    verificationType: "identity",
                    identityType: identityTypeApiValue,
                    identityNumber: identityNumber.isEmpty ? nil : identityNumber
                ),
                file: file
            )
            identityState = .pending
            await refreshKycStatuses()
            ToastManager.shared.show(type: .success, message: response.data.message)
        } catch {
            let apiMessage = (error as? APIError)?.errorMessage
            ToastManager.shared.show(type: .error, message: apiMessage ?? error.localizedDescription)
        }
    }

    func submitAddress() async {
        guard let file = addressFile else {
            ToastManager.shared.show(type: .error, message: "Please add a document file.")
            return
        }
        isUploadingKycDocument = true
        defer { isUploadingKycDocument = false }
        do {
            // Backend seems to require identity fields even for address verification.
            // We reuse already known identity data (if user has passed identity step).
            let idType = identityTypeApiValue
            let idNumber = identityNumber.isEmpty ? nil : identityNumber
            let response = try await api.storeKycDocument(
                KycDocumentStoreRequest(
                    verificationType: "address",
                    identityType: idType,
                    identityNumber: idNumber
                ),
                file: file
            )
            addressState = .pending
            await refreshKycStatuses()
            ToastManager.shared.show(type: .success, message: response.data.message)
        } catch {
            let apiMessage = (error as? APIError)?.errorMessage
            ToastManager.shared.show(type: .error, message: apiMessage ?? error.localizedDescription)
        }
    }
}

extension KycVerificationViewModel {
    static func mockIdentityPending() -> KycVerificationViewModel {
        KycVerificationViewModel(
            api: MockApiManager(),
            selectedTab: .identity,
            identityState: .pending,
            identityType: "National ID",
            identityNumber: "12345678",
            identityFileName: "IMG 1234.jpg"
        )
    }

    static func mockIdentityVerified() -> KycVerificationViewModel {
        KycVerificationViewModel(
            api: MockApiManager(),
            selectedTab: .identity,
            identityState: .verified,
            identityType: "National ID",
            identityNumber: "12345678",
            identityFileName: "IMG 1234.jpg"
        )
    }

    static func mockIdentityRejected() -> KycVerificationViewModel {
        KycVerificationViewModel(
            api: MockApiManager(),
            selectedTab: .identity,
            identityState: .rejected,
            identityType: "National ID",
            identityNumber: "12345678",
            identityFileName: "IMG 1234.jpg"
        )
    }

    static func mockAddressPending() -> KycVerificationViewModel {
        KycVerificationViewModel(
            api: MockApiManager(),
            selectedTab: .address,
            addressState: .pending,
            addressFileName: "IMG 1234.jpg"
        )
    }

    static func mockAddressVerified() -> KycVerificationViewModel {
        KycVerificationViewModel(
            api: MockApiManager(),
            selectedTab: .address,
            addressState: .verified,
            addressFileName: "IMG 1234.jpg"
        )
    }

    static func mockAddressRejected() -> KycVerificationViewModel {
        KycVerificationViewModel(
            api: MockApiManager(),
            selectedTab: .address,
            addressState: .rejected,
            addressFileName: "IMG 1234.jpg"
        )
    }
}
