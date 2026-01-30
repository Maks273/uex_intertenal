//
//  KycVerificationViewModel.swift
//  UEXiOS
//
//  Created by Maks Paidych on 2026-01-30.
//

import Combine

enum KycTab: String, CaseIterable, Identifiable {
    case identity
    case address
    case tier2

    var id: String { rawValue }

    var title: String {
        switch self {
        case .identity:
            return "Identity Verifications"
        case .address:
            return "Address Verifications"
        case .tier2:
            return "KYC Tier 2"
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
    @Published var selectedTab: KycTab
    @Published var identityState: KycVerificationState
    @Published var addressState: KycVerificationState

    @Published var identityType: String
    @Published var identityNumber: String
    @Published var identityFileName: String
    @Published var addressFileName: String

    let rejectedReasons: [String]

    init(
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
        self.selectedTab = selectedTab
        self.identityState = identityState
        self.addressState = addressState
        self.identityType = identityType
        self.identityNumber = identityNumber
        self.identityFileName = identityFileName
        self.addressFileName = addressFileName
        self.rejectedReasons = rejectedReasons
    }
}

extension KycVerificationViewModel {
    static func mockIdentityPending() -> KycVerificationViewModel {
        KycVerificationViewModel(
            selectedTab: .identity,
            identityState: .pending,
            identityType: "National ID",
            identityNumber: "12345678",
            identityFileName: "IMG 1234.jpg"
        )
    }

    static func mockIdentityVerified() -> KycVerificationViewModel {
        KycVerificationViewModel(
            selectedTab: .identity,
            identityState: .verified,
            identityType: "National ID",
            identityNumber: "12345678",
            identityFileName: "IMG 1234.jpg"
        )
    }

    static func mockIdentityRejected() -> KycVerificationViewModel {
        KycVerificationViewModel(
            selectedTab: .identity,
            identityState: .rejected,
            identityType: "National ID",
            identityNumber: "12345678",
            identityFileName: "IMG 1234.jpg"
        )
    }

    static func mockAddressPending() -> KycVerificationViewModel {
        KycVerificationViewModel(
            selectedTab: .address,
            addressState: .pending,
            addressFileName: "IMG 1234.jpg"
        )
    }

    static func mockAddressVerified() -> KycVerificationViewModel {
        KycVerificationViewModel(
            selectedTab: .address,
            addressState: .verified,
            addressFileName: "IMG 1234.jpg"
        )
    }

    static func mockAddressRejected() -> KycVerificationViewModel {
        KycVerificationViewModel(
            selectedTab: .address,
            addressState: .rejected,
            addressFileName: "IMG 1234.jpg"
        )
    }
}
