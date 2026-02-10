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
    @Binding var showError: Bool
    
    var placeholder: String
    var isMandatory: Bool
    var keyboardType: UIKeyboardType = .default
    var textInputAutocapitalization: TextInputAutocapitalization? = .never
    var cornerRadius: CGFloat = 15
    var borderColor: Color = .white.opacity(0.1)
    var secureField: Bool = false
    var isEmailField: Bool = false
    var onFocusChange: ((Bool) -> Void)?
    var inputTransform: ((String) -> String)? = nil
    @Binding var showFormatError: Bool
    private let focusBorderColor: Color = .primaryGreen
    private let errorBorderColor: Color = .primaryRed
    
    init(
        text: Binding<String>,
        placeholder: String,
        isMandatory: Bool,
        keyboardType: UIKeyboardType = .default,
        textInputAutocapitalization: TextInputAutocapitalization? = .never,
        cornerRadius: CGFloat = 15,
        borderColor: Color = .white.opacity(0.1),
        secureField: Bool = false,
        showError: Binding<Bool> = .constant(false),
        isEmailField: Bool = false,
        showFormatError: Binding<Bool> = .constant(false),
        inputTransform: ((String) -> String)? = nil,
        onFocusChange: ((Bool) -> Void)? = nil
    ) {
        self._text = text
        self.placeholder = placeholder
        self.isMandatory = isMandatory
        self.keyboardType = keyboardType
        self.textInputAutocapitalization = textInputAutocapitalization
        self.cornerRadius = cornerRadius
        self.borderColor = borderColor
        self.secureField = secureField
        self._showError = showError
        self.isEmailField = isEmailField
        self._showFormatError = showFormatError
        self.inputTransform = inputTransform
        self.onFocusChange = onFocusChange
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack(alignment: .center, spacing: 12) {
                VStack(alignment: .leading, spacing: 5) {
                    if isFocused || !text.isEmpty {
                        HStack(spacing: 0) {
                            Text(placeholder)
                                .customFont(font: .robotoRegular, size: .footnote)
                                .foregroundStyle(.tertiaryText)
                            
                            if isMandatory {
                                Text(" *")
                                    .customFont(font: .robotoRegular, size: .footnote)
                                    .foregroundStyle(.primaryGreen)
                            }
                        }
                    }
                    
                    if secureField {
                        SecuredTextFieldView(text: $text, parent: self, placeholder: placeholder, isMandatory: isMandatory)
                            .focused($isFocused)
                            .applyTextInputAutocapitalization(textInputAutocapitalization)
                            .onChange(of: text) { oldValue, newValue in
                                if let inputTransform {
                                    let transformed = inputTransform(newValue)
                                    if transformed != newValue {
                                        text = transformed
                                        return
                                    }
                                }
                                if !newValue.isEmpty && showError {
                                    showError = false
                                }
                            }
                            .onChange(of: isFocused) { oldValue, newValue in
                                if !newValue && isEmailField && !text.isEmpty {
                                    // Field lost focus, validate email
                                    if text.isValidEmail() {
                                        showFormatError = false
                                    } else {
                                        showFormatError = true
                                    }
                                }
                                onFocusChange?(newValue)
                            }
                    } else {
                        TextField("", text: $text)
                            .keyboardType(keyboardType)
                            .customFont(font: .robotoRegular, size: .headline)
                            .foregroundStyle(textColorForState)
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
                            .applyTextInputAutocapitalization(textInputAutocapitalization)
                            .focused($isFocused)
                            .onChange(of: text) { oldValue, newValue in
                                if let inputTransform {
                                    let transformed = inputTransform(newValue)
                                    if transformed != newValue {
                                        text = transformed
                                        return
                                    }
                                }
                                if !newValue.isEmpty && showError {
                                    showError = false
                                }
                            }
                            .onChange(of: isFocused) { oldValue, newValue in
                                if !newValue && isEmailField && !text.isEmpty {
                                    // Field lost focus, validate email
                                    if text.isValidEmail() {
                                        showFormatError = false
                                    } else {
                                        showFormatError = true
                                    }
                                }
                                onFocusChange?(newValue)
                            }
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
            .padding(.vertical, (isFocused || !text.isEmpty) ? 9 : 20)
            .padding(.horizontal, 20)
            .background(.primaryBackground)
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(borderColorForState, lineWidth: 1)
            )
            
            if showError && isMandatory && text.isEmpty {
                Text("\(placeholder) is required")
                    .customFont(font: .robotoRegular, size: .footnote)
                    .foregroundStyle(.primaryRed)
                    .padding(.leading, 20)
            }
            
            if showFormatError && isEmailField && !text.isEmpty {
                Text("Please enter a valid email address")
                    .customFont(font: .robotoRegular, size: .footnote)
                    .foregroundStyle(.primaryRed)
                    .padding(.leading, 20)
            }
        }
    }
    
    private var borderColorForState: Color {
        if (showError && isMandatory && text.isEmpty) || (showFormatError && isEmailField && !text.isEmpty) {
            return errorBorderColor
        }
        return isFocused ? focusBorderColor : borderColor
    }
    
    
    private var textColorForState: Color {
        if !text.isEmpty {
            return .primaryText
        }
        return .primaryGreen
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
