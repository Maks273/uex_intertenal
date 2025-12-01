//
//  LoggedInViewModel.swift
//  UEXiOS
//
//  Created by Maks Paidych on 01.12.2025.
//

import Combine
import Foundation

@MainActor class LoggedInViewModel: ObservableObject {
    @Published var currentScreen: SideMenuRowType = .dashboard
    @Published private(set) var notificationsCount: Int = 1
    
    let api: APIManagerProtocol
    
    init(api: APIManagerProtocol) {
        self.api = api
    }
}
