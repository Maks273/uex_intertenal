//
//  AsyncButton.swift
//  UEXiOS
//
//  Created by Maks Paidych on 24.11.2025.
//

import SwiftUI

struct AsyncButton<Content: View>: View {
    init(action: @escaping () async -> Void, @ViewBuilder label: @escaping () -> Content) {
        self.action = action
        self.label = label
    }
    
    let label: () -> Content
    let action: () async -> Void
    @State private var isPerformingTask = false
    
    var body: some View {
        Button {
            isPerformingTask = true
            Task {
                await action()
                isPerformingTask = false
            }
        } label: {
            label()
        }
        .disabled(isPerformingTask)
    }
}
