//
//  PrimaryActionButton.swift
//  UEXiOS
//
//  Created by Maks Paidych on 26.01.2026.
//

import SwiftUI

struct PrimaryActionButton: View {
    let title: String
    var systemImageName: String? = nil
    var isDisabled: Bool = false
    var verticalPaddingsForText: CGFloat? = 6
    let action: () -> Void

    var body: some View {
        Button {
            action()
        } label: {
            HStack(spacing: 15) {
                Text(title)
                    .customFont(font: .robotoBold, size: .headline)

                if let systemImageName {
                    Image(systemName: systemImageName)
                        .resizable()
                        .frame(width: 8, height: 12)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, verticalPaddingsForText)
        }
        .buttonStyle(.primary, isDisabled: isDisabled)
        .disabled(isDisabled)
        .allowsHitTesting(!isDisabled)
    }
}

struct PrimaryActionButton_Previews: PreviewProvider {
    static var previews: some View {
        VStack(spacing: 12) {
            PrimaryActionButton(title: "Review order") { }
            PrimaryActionButton(title: "+ Add") { }
            PrimaryActionButton(title: "Review order", systemImageName: "chevron.right") { }
            PrimaryActionButton(title: "Go to verification", isDisabled: true) { }
        }
        .padding()
        .background(Color.primaryBackground)
    }
}

