//
//  WindowManager.swift
//  UEXiOS
//
//  Created by Maks Paidych on 27.11.2025.
//

import SwiftUI
import Combine

final class WindowManager: ObservableObject {
    @Published var currentWindow: Window = .launch
    
    init() {
        self.currentWindow = KeychainManager.shared.getAccessToken() == nil ? .launch : .main
    }

}
