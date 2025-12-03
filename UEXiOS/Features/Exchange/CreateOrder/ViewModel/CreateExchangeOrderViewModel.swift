//
//  CreateExchangeOrderViewModel.swift
//  UEXiOS
//
//  Created by Maks Paidych on 02.12.2025.
//

import Foundation
import Combine

@MainActor class CreateExchangeOrderViewModel: ObservableObject {
    @Published var fromAmount: String = ""
    @Published var toAmount: String = ""
    
    private let api: APIManagerProtocol
    
    init(api: APIManagerProtocol) {
        self.api = api
    }
}
