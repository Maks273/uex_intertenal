//
//  SecurityVerificationViewModel.swift
//  UEXiOS
//
//  Created by Maks Paidych on 24.11.2025.
//

import Foundation
import Combine

@MainActor class SecurityVerificationViewModel: ObservableObject {
    @Published var codes: [String] = Array(repeating: "", count: 6)
    @Published var isFirstResponders: [Bool] = [true, false, false, false, false, false]
    
    func changeFirstResponder(_ idx: Int) {
        for i in 0..<isFirstResponders.count {
            if i != idx {
                isFirstResponders[i] = false
            } else {
                isFirstResponders[i] = true
            }
        }
    }
}
