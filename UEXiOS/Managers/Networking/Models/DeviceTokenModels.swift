//
//  DeviceTokenModels.swift
//  UEXiOS
//

import Foundation

struct DeviceTokenRegisterRequest: Encodable {
    let device_token: String
    let platform: String
}

struct DeviceTokenRemoveRequest: Encodable {
    let device_token: String
}
