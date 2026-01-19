//
//  TabBarView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 15.01.2026.
//

import SwiftUI
import UIKit

enum Tab: CaseIterable, Identifiable {
    case home
    case wallets
    case transactions
    case account
    
    var id: Self { self }
    
    var title: String {
        switch self {
        case .home: return "Home"
        case .wallets: return "Cash wallets"
        case .transactions: return "Transactions"
        case .account: return "Account"
        }
    }
    
    var icon: Image {
        switch self {
        case .home: return Image(.homeIc)
        case .wallets: return Image(.cardIc)
        case .transactions: return Image(.transactionIc)
        case .account: return Image(.personIc)
        }
    }
    
}

struct TabBarView: View {
    static let height: CGFloat = 85
    
    @Binding var selectedTab: Tab
    
    var body: some View {
        tabContent
            .frame(maxWidth: .infinity)
            .frame(height: Self.height)
            .background(tabBackground)
            .overlay(tabBorder)
            .shadow(color: .black.opacity(0.2), radius: 20, x: 0, y: -4)
            .cornerRadius(28, corners: [.topLeft, .topRight])
    }
    
    private var tabContent: some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                ForEach(Tab.allCases) { tab in
                    tabButton(for: tab)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 14)
            
            Color.clear
                .frame(height: bottomSafeAreaInset)
        }
    }
    
    private func tabButton(for tab: Tab) -> some View {
        Button {
            selectedTab = tab
        } label: {
            VStack(spacing: 6) {
                tab.icon
                    .renderingMode(.template)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 24, height: 24)
                    .foregroundStyle(
                        selectedTab == tab ? .white : .white.opacity(0.6)
                    )
                
                Text(tab.title)
                    .customFont(font: .robotoRegular, size: .body)
                    .foregroundStyle(
                        selectedTab == tab ? .white : .white.opacity(0.6)
                    )
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
        }
    }
    
    private var tabBackground: some View {
        ZStack {
            tabBlurBackground
            Color("TabBarBackground")
        }
    }
    
    private var tabBorder: some View {
        Rectangle()
            .frame(height: 1)
            .foregroundStyle(Color.white.opacity(0.08))
            .frame(maxHeight: .infinity, alignment: .top)
    }
    
    private var tabBlurBackground: some View {
        VisualEffectView(effect: UIBlurEffect(style: .systemUltraThinMaterialDark))
    }
    
    private var bottomSafeAreaInset: CGFloat {
        let scenes = UIApplication.shared.connectedScenes
        let windowScene = scenes.first { $0 is UIWindowScene } as? UIWindowScene
        let keyWindow = windowScene?.windows.first { $0.isKeyWindow }
        return keyWindow?.safeAreaInsets.bottom ?? 0
    }
}

// Helper view for background blur (for iOS)
struct VisualEffectView: UIViewRepresentable {
    var effect: UIVisualEffect?
    
    func makeUIView(context: UIViewRepresentableContext<Self>) -> UIVisualEffectView {
        UIVisualEffectView(effect: effect)
    }
    
    func updateUIView(_ uiView: UIVisualEffectView, context: UIViewRepresentableContext<Self>) {
        uiView.effect = effect
    }
}
