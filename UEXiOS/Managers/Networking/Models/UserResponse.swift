//
//  UserResponse.swift
//  UEXiOS
//
//  Created by Maks Paidych on 28.01.2026.
//

import Foundation

// MARK: - Models
struct UserResponse: Decodable, Identifiable {
    var id: Int?
    var email: String?
    var firstName: String?
    var lastName: String?
    var fullName: String?
    var phone: String?
    var isAddressVerified: Bool?
    var isIdentityVerified: Bool?
    var isSubVerified: Bool?
    var profile: UserProfile?
    var verification: UserVerification?
    var picture: String?
    var pictureThumb: String?
    var type: String?
    var applicantId: String?
    var totalVolumes: String?
    var nameMismatchAttempts: Int?
    var createdAt: String?
}

struct UserProfile: Decodable {
    var id: Int?
    var is2faEnabled: Bool?
    var isTxn2faEnabled: Bool?
    var testUser: Bool?
    var emailVerification: Bool?
    var defaultCurrency: String?
    var country: Country?
    var state: String?
    var city: String?
    var address1: String?
    var address2: String?
    var zipCode: String?
    var confirmResident: String?
    var accreditationFile: String?
    var isExistAddress: Bool?

    init(
        id: Int? = nil,
        is2faEnabled: Bool? = nil,
        isTxn2faEnabled: Bool? = nil,
        testUser: Bool? = nil,
        emailVerification: Bool? = nil,
        defaultCurrency: String? = nil,
        country: Country? = nil,
        state: String? = nil,
        city: String? = nil,
        address1: String? = nil,
        address2: String? = nil,
        zipCode: String? = nil,
        confirmResident: String? = nil,
        accreditationFile: String? = nil,
        isExistAddress: Bool? = nil
    ) {
        self.id = id
        self.is2faEnabled = is2faEnabled
        self.isTxn2faEnabled = isTxn2faEnabled
        self.testUser = testUser
        self.emailVerification = emailVerification
        self.defaultCurrency = defaultCurrency
        self.country = country
        self.state = state
        self.city = city
        self.address1 = address1
        self.address2 = address2
        self.zipCode = zipCode
        self.confirmResident = confirmResident
        self.accreditationFile = accreditationFile
        self.isExistAddress = isExistAddress
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: AnyCodingKey.self)
        
        func decodeFirst<T: Decodable>(_ type: T.Type, keys: [String]) -> T? {
            for key in keys {
                do {
                    if let value = try c.decodeIfPresent(T.self, forKey: AnyCodingKey(key)) {
                        return value
                    }
                } catch {
                    continue
                }
            }
            return nil
        }

        id = decodeFirst(Int.self, keys: ["id"])

        is2faEnabled = decodeFirst(
            Bool.self,
            keys: ["is_2fa_enabled", "is2faEnabled", "is2FaEnabled"]
        )

        isTxn2faEnabled = decodeFirst(
            Bool.self,
            keys: ["is_txn_2fa_enabled", "isTxn2faEnabled", "isTxn2FaEnabled"]
        )

        testUser = decodeFirst(
            Bool.self,
            keys: ["test_user", "testUser"]
        )

        emailVerification = decodeFirst(
            Bool.self,
            keys: ["email_verification", "emailVerification"]
        )

        defaultCurrency = decodeFirst(
            String.self,
            keys: ["default_currency", "defaultCurrency"]
        )

        country = decodeFirst(Country.self, keys: ["country"])
        state = decodeFirst(String.self, keys: ["state"])
        city = decodeFirst(String.self, keys: ["city"])

        address1 = decodeFirst(
            String.self,
            keys: ["address_1", "address1"]
        )

        address2 = decodeFirst(
            String.self,
            keys: ["address_2", "address2"]
        )

        zipCode = decodeFirst(
            String.self,
            keys: ["zip_code", "zipCode"]
        )

        confirmResident = decodeFirst(
            String.self,
            keys: ["confirm_resident", "confirmResident"]
        )

        accreditationFile = decodeFirst(
            String.self,
            keys: ["accreditation_file", "accreditationFile"]
        )

        isExistAddress = decodeFirst(
            Bool.self,
            keys: ["is_exist_address", "isExistAddress"]
        )
    }

   
}

private struct AnyCodingKey: CodingKey, Hashable {
    var stringValue: String
    var intValue: Int? { nil }
    init(_ string: String) { self.stringValue = string }
    init?(stringValue: String) { self.stringValue = stringValue }
    init?(intValue: Int) { return nil }
}

struct Country: Decodable {
    var id: Int?
    var name: String?
    var shortName: String?
    var iso3: String?
    var numberCode: Int?
    var phoneCode: Int?

}

struct UserVerification: Decodable {
    var isAddressVerified: Bool?
    var isIdentityVerified: Bool?
    var isSubVerified: Bool?
    var step: Int?

    
}

enum KYCStatus {
    case verified
    case notPassed
}

