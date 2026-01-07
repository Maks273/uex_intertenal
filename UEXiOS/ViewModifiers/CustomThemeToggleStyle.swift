//
//  CustomToggleStyle.swift
//  UEXiOS
//
//  Created by Maks Paidych on 07.01.2026.
//

import SwiftUI

struct CustomThemeToggleStyle: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack {
            configuration.label
            
            ZStack {
                // Track
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color.white.opacity(0.1))
                    .frame(width: 50, height: 30)
                
                // Thumb with icon
                Circle()
                    .fill(configuration.isOn ? Color.gray.opacity(0.1) : Color.primaryBlue)
                    .frame(width: 29, height: 29)
                    .overlay {
                        Image(configuration.isOn ? .nightSwitcherIcon : .daySwitcherIcon)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 25, height: 25)
                    }
                    .offset(x: configuration.isOn ? -10 : 10)
                    .animation(.spring(response: 0.3, dampingFraction: 0.7), value: configuration.isOn)
            }
            .onTapGesture {
                withAnimation {
                    configuration.isOn.toggle()
                }
            }
        }
    }
}

