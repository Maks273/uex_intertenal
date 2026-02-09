//
//  UexSearchBar.swift
//  UEXiOS
//
//  Created by Maks Paidych on 20.01.2026.
//

import SwiftUI

struct UexSearchBar: View {
    @Environment(\.hasKeyboardDoneToolbarHost) private var hasKeyboardDoneToolbarHost

    @Binding var searchText: String
    @FocusState private var isFocused: Bool
    
    var body: some View {
        HStack(alignment: .center, spacing: 11) {
            Image(.searchIc)
            
            TextField("", text: $searchText)
                .placeholder(when: searchText.isEmpty) {
                    Text("Search")
                        .customFont(font: .robotoMedium, size: .body)
                        .foregroundStyle(.tertiaryText)
                }
                .customFont(font: .robotoMedium, size: .body)
                .foregroundStyle(.primaryText)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
                .submitLabel(.done)
                .focused($isFocused)
                .onSubmit {
                    isFocused = false
                    hideKeyboard()
                }
                .padding(.trailing, 10)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(.white.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .toolbar {
            if !hasKeyboardDoneToolbarHost {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") {
                        isFocused = false
                        hideKeyboard()
                    }
                }
            }
        }
    }
}
