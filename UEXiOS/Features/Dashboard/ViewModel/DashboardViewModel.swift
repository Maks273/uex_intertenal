//
//  DashboardViewModel.swift
//  UEXiOS
//
//  Created by Maks Paidych on 27.11.2025.
//

import Foundation
import Combine

@MainActor class DashboardViewModel: ObservableObject {
    @Published private(set) var notificationsCount: Int = 1
    
    let api: APIManagerProtocol
    
    init(api: APIManagerProtocol) {
        self.api = api
    }
}
