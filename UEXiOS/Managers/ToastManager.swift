//
//  ToastManager.swift
//  UEXiOS
//
//  Created by Maks Paidych on 02.02.2026.
//

import Combine
import Foundation
import SwiftUI


final class ToastManager: ObservableObject {
    static let shared = ToastManager()
    
    @Published var toast: Toast?
    
    func show(
        type: ToastType,
        message: String,
        duration: Double = 3
    ) {
        let toast = Toast(type: type, message: message, duration: duration)
        self.toast = toast
        
        ToastHaptic.trigger(for: type)
        
        DispatchQueue.main.asyncAfter(deadline: .now() + duration) {
            if self.toast == toast {
                withAnimation {
                    self.toast = nil
                }
            }
        }
    }
}
