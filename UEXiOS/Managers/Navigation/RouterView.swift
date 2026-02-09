//
//  RouterView.swift
//  DeepLock
//
//  Created by Maks Paidych on 17.10.2025.
//

import SwiftUI
import Combine

struct RouterView<Content: View>: View {
    @StateObject private var router = Router()
    @EnvironmentObject private var windowManager: WindowManager
    private let content: Content
    
    init(@ViewBuilder content: @escaping () -> Content) {
        self.content = content()
    }

    var body: some View {
        NavigationStack(path: $router.globalPath) {
            content
                .navigationDestination(for: AppRoute.self) { route in
                    router.view(for: route)
                }
        }
        // Prevent system keyboard avoidance from shifting layouts.
        // Individual screens can still use their own scroll behavior if needed.
        .ignoresSafeArea(.keyboard, edges: .bottom)
        // Provide a single global keyboard "Done" toolbar host to avoid duplicates.
        .focusCancellable()
        .environmentObject(router)
        .onAppear {
            router.windowManager = windowManager
        }
    }
}
