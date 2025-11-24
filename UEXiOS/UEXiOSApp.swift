//
//  UEXiOSApp.swift
//  UEXiOS
//
//  Created by Maks Paidych on 24.11.2025.
//

import SwiftUI

@main
struct UEXiOSApp: App {
    @State private var isSplashActive = false
    
    var body: some Scene {
        WindowGroup {
//            RouterView {
                if isSplashActive {
                    ContentView()
                } else {
                    SplashView(isActive: $isSplashActive)
                }
//            }
        }
    }
}
