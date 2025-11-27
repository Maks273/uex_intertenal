//
//  CustomTextField.swift
//  UEXiOS
//
//  Created by Maks Paidych on 17.03.2025.
//

import SwiftUI

struct CustomTextField: View, SecuredTextFieldParentProtocol {
    @Binding var text: String
    @State var hideKeyboard: (() -> Void)?
    @State var toggleSecure: ((Bool) -> Void)?
    @State private var isSecure: Bool = true
    @FocusState private var isFocused: Bool
    
    var placeholder: String
    var isMandatory: Bool
    var keyboardType: UIKeyboardType = .default
    var cornerRadius: CGFloat = 15
    var borderColor: Color = .white.opacity(0.1)
    var secureField: Bool = false
    private let focusBorderColor: Color = .primaryGreen
    
    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 5) {
                if isFocused {
                    Text(placeholder + (isMandatory ? " *" : ""))
                        .customFont(font: .robotoRegular, size: .footnote)
                        .foregroundStyle(.tertiaryText)
                }
                
                if secureField {
                    SecuredTextFieldView(text: $text, parent: self, placeholder: placeholder)
                        .focused($isFocused)
                } else {
                    TextField("", text: $text)
                        .keyboardType(keyboardType)
                        .customFont(font: .robotoRegular, size: .headline)
                        .foregroundStyle(.primaryText)
                        .placeholder(when: text.isEmpty && !isFocused) {
                            HStack(spacing: 3) {
                                Text(placeholder)
                                    .foregroundStyle(.tertiaryText)
                                
                                if (isMandatory) {
                                    Text("*")
                                        .foregroundStyle(.primaryGreen)
                                }
                            }
                            .customFont(font: .robotoRegular, size: .headline)
                        }
                        .focused($isFocused)
                }
            }
            
            if secureField {
                Button {
                    isSecure.toggle()
                    performToggleSecure()
                } label: {
                    Image(isSecure ? .eyeClosedIc : .eyeIc)
                }
            }
        }
        .padding(.vertical, isFocused ? 9 : 20)
        .padding(.horizontal, 20)
        .background(.primaryBackground)
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
        .overlay(
            RoundedRectangle(cornerRadius: cornerRadius)
                .stroke(isFocused ? focusBorderColor : borderColor, lineWidth: 1)
        )
    }
    
    private func performHideKeyboard() {
        guard let hideKeyboard = self.hideKeyboard else { return }
        hideKeyboard()
    }
    
    private func performToggleSecure() {
        guard let toggleSecure = self.toggleSecure else { return }
        toggleSecure(isSecure)
    }
}
