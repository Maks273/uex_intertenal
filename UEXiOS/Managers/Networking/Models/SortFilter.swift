//
//  SortFilter.swift
//  UEXiOS
//
//  Created by Maks Paidych on 14.08.2025.
//

import SwiftUI

struct AllFilters: Decodable {
    let categories: [SortFilter]
    let difficulties: [SortFilter]
    let durations: [SortFilter]
    let ratings: [SortFilter]
}

struct SortFilter: Decodable, Identifiable {
    let id: Int
    let name: String
    var isSelected: Bool = false
    
    private enum CodingKeys: String, CodingKey {
        case id
        case name
    }
}

struct SortFilterSection: Identifiable {
    let title: String
    let icon: Image
    var options: [SortFilter]
    var isExpanded: Bool
    
    var id: String { title }
}
