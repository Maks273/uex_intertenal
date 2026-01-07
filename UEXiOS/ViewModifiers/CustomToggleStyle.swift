//
//  CustomToggleStyle.swift
//  UEXiOS
//
//  Custom theme toggle with only an image as the thumb.
//

import SwiftUI

struct CustomThemeToggleStyle: ToggleStyle {
    func makeVStack() -> some View { EmptyView() } // keep file non-empty for tooling
    
    func makeBody(configuration: Configuration) -> some View {
        HStack {
            configuration.label
            
            ZStack {
                // Track
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color.white.opacity(0.1))
                    .frame(width: 50, height: 30)
                
                // Thumb (only image, no background circle)
                Image(configuration.isOn ? .nightSwitcherIcon : .daySwitcherIcon)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 26, height: 26)
                    .offset(x: configuration.isOn ? -10 : 10)
                    .animation(.spring(response: 0.3, dampingFraction: 0.7), value: configuration.isOn)
            }
            .contentShape(Rectangle()) // make whole track tappable
            .onTapGesture {
                withAnimation {
                    configuration.isOn.toggle()
                }
            }
        }
    }
}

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
                    .fill(configuration.isOn ? Color.primaryBlue : Color.gray.opacity(0.5))
                    .frame(width: 26, height: 26)
                    .overlay {
                        Image(configuration.isOn ? .nightSwitcherIcon : .daySwitcherIcon)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 16, height: 16)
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

