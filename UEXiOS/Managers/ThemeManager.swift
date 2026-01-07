//
//  ThemeManager.swift
//  UEXiOS
//
//  Created by Maks Paidych on 07.01.2026.
//

import SwiftUI
import Combine

@MainActor
final class ThemeManager: ObservableObject {
    @AppStorage("uex_isDarkMode") private var isDarkModeStorage: Bool = true
    
    @Published var colorScheme: ColorScheme? = .dark
    
    init() {
        colorScheme = isDarkModeStorage ? .dark : .light
    }
    
    func toggle() {
        isDarkModeStorage.toggle()
        colorScheme = isDarkModeStorage ? .dark : .light
    }
}


