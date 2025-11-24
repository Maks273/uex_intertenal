//
//  LoginViewModel.swift
//  UEXiOS
//
//  Created by Maks Paidych on 24.11.2025.
//

import Foundation
import Combine

@MainActor class LoginViewModel: ObservableObject {
    @Published var email: String = ""
    @Published var password: String = ""
    
}
