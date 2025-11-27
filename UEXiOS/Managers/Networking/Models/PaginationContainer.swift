//
//  PaginationContainer.swift
//  UEXiOS
//
//  Created by Maks Paidych on 13.08.2025.
//

import Foundation

struct PaginationContainer<T: Decodable>: Decodable {
    let count: Int
    let next: String?
    let previous: String?
    let results: [T]
}
