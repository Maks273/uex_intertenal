//
//  ExchangeViewModel.swift
//  UEXiOS
//
//  Created by Maks Paidych on 02.12.2025.
//

import Foundation
import Combine

@MainActor class ExchangeViewModel: ObservableObject {
    @Published var fromAmount: String = "1"
    @Published var toAmount: String = "1.35"
    @Published private(set) var currentStep: Int = 1

    var title: String {
        switch currentStep {
        case 1: return "EXCHANGE"
        case 2: return "CONFIRM EXCHANGE"
        case 3: return "EXCHANGE COMPLETE"
        case 4: return "Rate your experience"
        default: ""
        }
        return ""
    }
    let maxSteps: Int = 3
    let api: APIManagerProtocol
    
    init(api: APIManagerProtocol) {
        self.api = api
    }
    
    func back() {
        currentStep -= 1
    }
    
    func reviewOrder() {
        currentStep += 1
    }
    
    func completeExchange() {
        currentStep += 1
    }
    
    func writeReview() {
        currentStep += 1
    }
}
