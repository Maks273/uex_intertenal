//
//  TabBarView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 15.01.2026.
//

import SwiftUI
import UIKit

struct TabBarView: View {
    static let height: CGFloat = 85
    struct TabItem: Identifiable {
        let id = UUID()
        let title: String
        let icon: Image
        let route: SideMenuRowType
        let isEnabled: Bool
    }
    
    @Binding var selectedTab: SideMenuRowType
    
    private let tabs: [TabItem] = [
        TabItem(title: "Home", icon: Image(.dashboardIc), route: .dashboard, isEnabled: true),
        TabItem(title: "Cash wallets", icon: Image(.cardIc), route: .exchange, isEnabled: false),
        TabItem(title: "Transactions", icon: Image(.transactionIc), route: .transactions, isEnabled: true),
        TabItem(title: "Account", icon: Image(.personIc), route: .receiveCrypto, isEnabled: false)
    ]
    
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
                ForEach(tabs) { tab in
                    tabButton(for: tab)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 14)
            .padding(.bottom, 0)
            
            Color.clear
                .frame(height: bottomSafeAreaInset)
        }
    }
    
    private func tabButton(for tab: TabItem) -> some View {
        Button {
            if tab.isEnabled {
                selectedTab = tab.route
            }
        } label: {
            VStack(spacing: 6) {
                tab.icon
                    .renderingMode(.template)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 24, height: 24)
                    .foregroundStyle(selectedTab == tab.route ? .white : .white.opacity(0.6))
                
                Text(tab.title)
                    .customFont(font: .robotoRegular, size: .body)
                    .foregroundStyle(selectedTab == tab.route ? .white : .white.opacity(0.6))
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .opacity(tab.isEnabled ? 1 : 0.5)
        }
        .buttonStyle(PlainButtonStyle())
        .disabled(!tab.isEnabled)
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


#Preview {
    ZStack {
        Color.black.ignoresSafeArea()
        VStack {
            Spacer()
            TabBarView(selectedTab: .constant(.dashboard))
        }
        .ignoresSafeArea(edges: .bottom)
    }
}

