//
//  HoldItemViewData.swift
//  UEXiOS
//
//  Created by Maks Paidych on 21.01.2026.
//

import SwiftUI

struct HoldItemViewData: Identifiable {
    let id: String
    let title: String
    let amountText: String
    let processingTimeText: String
    let description: String
    let entities: [UexHoldEntity]
}

struct HoldItemEntity: Identifiable {
    let id: Int
    let amountText: String
    let unlockTimeText: String
}
