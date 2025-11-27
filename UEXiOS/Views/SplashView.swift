//
//  SplashView.swift
//  DeepLock
//
//  Created by Maks Paidych on 17.10.2025.
//

import SwiftUI

struct SplashView: View {
    @State private var scale = 0.7
    @Binding var isActive: Bool
    
    var body: some View {
        Image(.backgraundIc)
            .resizable()
            .overlay(alignment: .center) {
                Image(.logoIc)
            }
            .ignoresSafeArea()
            .onAppear {
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                    withAnimation {
                        isActive = true
                    }
                }
            }
    }
}

#Preview {
    SplashView(isActive: .constant(false))
}
