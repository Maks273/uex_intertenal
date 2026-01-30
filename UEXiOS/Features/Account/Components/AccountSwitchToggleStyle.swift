//
//  AccountSwitchToggleStyle.swift
//  UEXiOS
//
//  Created by Maks Paidych on 2026-01-30.
//

import SwiftUI

struct AccountSwitchToggleStyle: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20)
                .fill(configuration.isOn ? Color.white.opacity(0.65) : Color.white.opacity(0.1))
                .frame(width: 52, height: 30)

            Circle()
                .fill(configuration.isOn ? Color.primaryBlue : Color.white)
                .frame(width: 25, height: 25)
                .overlay {
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(configuration.isOn ? .primaryDarkBlue : .primaryCustomBlack, lineWidth: 1)
                }
                .offset(x: configuration.isOn ? 11 : -11)
                .animation(.spring(response: 0.25, dampingFraction: 0.7), value: configuration.isOn)

        }
        .onTapGesture {
            configuration.isOn.toggle()
        }
    }
}

private struct AccountSwitchToggleStylePreview: View {
    @State private var isOn = true

    var body: some View {
        Toggle("Face ID enabled", isOn: $isOn)
            .toggleStyle(AccountSwitchToggleStyle())
            .padding()
            .background(Color.primaryBackground)
    }
}

#Preview("AccountSwitchToggleStyle") {
    AccountSwitchToggleStylePreview()
}
