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

}

struct UserProfile: Decodable {
    var id: Int?
    var is2faEnabled: Bool?
    var isTxn2faEnabled: Bool?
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

