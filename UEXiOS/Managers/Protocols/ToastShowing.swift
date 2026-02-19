//
//  ToastShowing.swift
//  UEXiOS
//

import Foundation
import SwiftUI

/// Abstraction for showing toasts. Inject via init in ViewModels or via \.toast in Views so tests can pass a mock.
protocol ToastShowing: AnyObject {
    func show(type: ToastType, message: String)
}

private struct ToastShowingKey: EnvironmentKey {
    static let defaultValue: ToastShowing = ToastManager.shared
}

extension EnvironmentValues {
    var toast: ToastShowing {
        get { self[ToastShowingKey.self] }
        set { self[ToastShowingKey.self] = newValue }
    }
}
