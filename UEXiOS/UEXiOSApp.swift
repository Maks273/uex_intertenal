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
    @StateObject private var windowManager = WindowManager()
    
    private let apiManager = APIManager()
    
    var body: some Scene {
        WindowGroup {
            RouterView {
                if isSplashActive {
                    switch windowManager.currentWindow {
                    case .launch:
                        LaunchView(api: apiManager)
                    case .main:
                        DashboardView(viewModel: DashboardViewModel(api: apiManager))
                    }
                } else {
                    SplashView(isActive: $isSplashActive)
                }
            }
        }
        .environmentObject(windowManager)
    }
}
