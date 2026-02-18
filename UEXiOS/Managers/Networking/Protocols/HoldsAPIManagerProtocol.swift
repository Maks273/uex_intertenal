//
//  HoldsAPIManagerProtocol.swift
//  UEXiOS
//
//  Created by Maks Paidych on 20.01.2026.
//

import Foundation

protocol HoldsAPIManagerProtocol {
    func getUexHolds() async throws -> UexHoldsResponse
    func getUexHolds(currencyId: Int) async throws -> UexHoldsResponse
}

