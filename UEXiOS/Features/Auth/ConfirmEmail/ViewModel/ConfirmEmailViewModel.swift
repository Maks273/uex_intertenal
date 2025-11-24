//
//  ConfirmEmailViewModel.swift
//  UEXiOS
//
//  Created by Maks Paidych on 24.11.2025.
//

import Foundation
import Combine

@MainActor class ConfirmEmailViewModel: ObservableObject {
    
    let email: String
    
    init(email: String) {
        self.email = email
    }
}
