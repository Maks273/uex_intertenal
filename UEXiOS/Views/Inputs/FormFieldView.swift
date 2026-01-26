//
//  FormFieldView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 22.01.2026.
//

import SwiftUI

struct FormFieldView<Trailing: View>: View {
    @Binding var text: String
    let placeholder: String
    var keyboardType: UIKeyboardType = .default
    var textInputAutocapitalization: TextInputAutocapitalization? = .never
    var autocorrectionDisabled: Bool = true
    var font: FontName = .robotoRegular
    var fontSize: FontSize = .headline
    let trailing: Trailing
    
    @FocusState private var isFocused: Bool
    
    init(
        text: Binding<String>,
        placeholder: String,
        keyboardType: UIKeyboardType = .default,
        textInputAutocapitalization: TextInputAutocapitalization? = .never,
        autocorrectionDisabled: Bool = true,
        font: FontName = .robotoRegular,
        fontSize: FontSize = .headline,
        @ViewBuilder trailing: () -> Trailing = { EmptyView() }
    ) {
        self._text = text
        self.placeholder = placeholder
        self.keyboardType = keyboardType
        self.textInputAutocapitalization = textInputAutocapitalization
        self.autocorrectionDisabled = autocorrectionDisabled
        self.font = font
        self.fontSize = fontSize
        self.trailing = trailing()
    }
    
    var body: some View {
        HStack(spacing: DesignSystem.Spacing.s) {
            TextField(placeholder, text: $text)
                .customFont(font: font, size: fontSize)
                .foregroundStyle(isFocused ? .primaryGreen : .primaryText)
                .keyboardType(keyboardType)
                .autocorrectionDisabled(autocorrectionDisabled)
                .submitLabel(.done)
                .focused($isFocused)
                .tint(.primaryGreen)
                .onSubmit {
                    isFocused = false
                    hideKeyboard()
                }
            
            trailing
        }
        .padding(DesignSystem.Spacing.m)
        .background(Color.primaryBackground)
        .clipShape(RoundedRectangle(cornerRadius: DesignSystem.Radius.l))
        .overlay(
            RoundedRectangle(cornerRadius: DesignSystem.Radius.l)
                .stroke(isFocused ? Color.primaryGreenBorder : Color.white.opacity(DesignSystem.Opacity.subtle), lineWidth: DesignSystem.Border.thin)
        )
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Done") {
                    isFocused = false
                    hideKeyboard()
                }
            }
        }
        .applyTextInputAutocapitalization(textInputAutocapitalization)
    }
}

private extension View {
    @ViewBuilder
    func applyTextInputAutocapitalization(_ value: TextInputAutocapitalization?) -> some View {
        if let value {
            self.textInputAutocapitalization(value)
        } else {
            self
        }
    }
}

