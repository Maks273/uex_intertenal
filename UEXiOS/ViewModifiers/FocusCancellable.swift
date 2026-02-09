//
//  FocusCancellable.swift
//  UEXiOS
//
//  Created by Maks Paidych on 27.11.2025.
//

import SwiftUI

struct FocusCancellable: ViewModifier {
    @Environment(\.hasKeyboardDoneToolbarHost) private var hasKeyboardDoneToolbarHost

    func body(content: Content) -> some View {
        if hasKeyboardDoneToolbarHost {
            content
        } else {
            content
                .environment(\.hasKeyboardDoneToolbarHost, true)
                .toolbar {
                    ToolbarItem(placement: .keyboard) {
                        HStack {
                            Spacer()
                            Button {
                                UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                            } label: {
                                Text("Done")
                            }
                        }
                    }
                }
        }
    }
}
