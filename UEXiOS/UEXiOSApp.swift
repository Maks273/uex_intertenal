//
//  UEXiOSApp.swift
//  UEXiOS
//
//  Created by Maks Paidych on 24.11.2025.
//

import SwiftUI

@main
struct UEXiOSApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @State private var isSplashActive = false
    @StateObject private var windowManager = WindowManager()
    @StateObject private var themeManager = ThemeManager()
    
    private let apiManager = APIManager()
    
    var body: some Scene {
        WindowGroup {
            RouterView {
                if isSplashActive {
                    switch windowManager.currentWindow {
                    case .launch:
                        LaunchView(api: apiManager)
                    case .loading:
                        FullScreenLoaderView()
                    case .main:
                        LoggedInView(viewModel: LoggedInViewModel(api: apiManager, windowManager: windowManager))
                    }
                } else {
                    SplashView(isActive: $isSplashActive)
                }
            }
            .preferredColorScheme(themeManager.colorScheme)
        }
        .environmentObject(windowManager)
        .environmentObject(themeManager)
    }
}
