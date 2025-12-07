//
//  ReceiveCryptoViewModel.swift
//  UEXiOS
//
//  Created by Maks Paidych on 07.12.2025.
//

import Foundation
import Combine

@MainActor class ReceiveCryptoViewModel: ObservableObject {
    @Published private(set) var currentStep: Int = 1
    @Published var searchText: String = ""
    
    var title: String {
        switch currentStep {
        case 1: return "SELECT CRYPTO"
        case 2: return "SELECT NETWORK"
        case 3: return "RECEIVE CRYPTO"
        default: return ""
        }
    }
    let maxSteps: Int = 3
    private let api: APIManagerProtocol

    
    init(api: APIManagerProtocol) {
        self.api = api
    }
    
    func nextStep() {
        guard currentStep < maxSteps else { return }
        currentStep += 1
    }
}
