//
//  DashboardViewModel.swift
//  UEXiOS
//
//  Created by Maks Paidych on 27.11.2025.
//

import Foundation
import Combine

@MainActor class DashboardViewModel: ObservableObject {
    
    let api: APIManagerProtocol
    
    init(api: APIManagerProtocol) {
        self.api = api
    }
}
