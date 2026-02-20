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
    
    /// Show one toast at a time. If a toast is already visible, this call is ignored until it is dismissed.
    func show(
        type: ToastType,
        message: String,
        duration: Double = 3
    ) {
        let trimmed = message.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.lowercased() == "cancelled" { return }
        guard toast == nil else { return }
        let newToast = Toast(type: type, message: message, duration: duration)
        self.toast = newToast
        ToastHaptic.trigger(for: type)
        DispatchQueue.main.asyncAfter(deadline: .now() + duration) {
            if self.toast == newToast {
                withAnimation {
                    self.toast = nil
                }
            }
        }
    }
}

extension ToastManager: ToastShowing {
    func show(type: ToastType, message: String) {
        show(type: type, message: message, duration: 3)
    }
}
