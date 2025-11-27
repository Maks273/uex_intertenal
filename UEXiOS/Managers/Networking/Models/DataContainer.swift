//
//  DataContainer.swift
//  UEXiOS
//
//  Created by Maks Paidych on 11.08.2025.
//

import Foundation

struct DataContainer<T: Decodable>: Decodable {
    let data: T
    let status: Bool
}

struct OptionalDataContainer<T: Decodable>: Decodable {
    let data: T?
    let code: Int
    let message: String
}
