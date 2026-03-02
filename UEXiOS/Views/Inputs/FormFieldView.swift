//
//  FormFieldView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 22.01.2026.
//

import SwiftUI

struct FormFieldView<Trailing: View>: View {
    @Environment(\.hasKeyboardDoneToolbarHost) private var hasKeyboardDoneToolbarHost

    @Binding var text: String
    let title: String?
    let placeholder: String
    var keyboardType: UIKeyboardType = .default
    var textInputAutocapitalization: TextInputAutocapitalization? = .never
    var autocorrectionDisabled: Bool = true
    var inputTransform: ((String) -> String)? = nil
    var font: FontName = .robotoRegular
    var fontSize: FontSize = .headline
    var fieldHeight: CGFloat?
    var floatingLabelFontSize: FontSize
    var placeholderFontSize: FontSize
    var isMandatory: Bool = false
    var isEmailField: Bool = false
    @Binding var showError: Bool
    @Binding var showFormatError: Bool
    var onPasteFromKeyboard: (() -> Void)? = nil
    let trailing: Trailing
    
    @FocusState private var isFocused: Bool
    @State private var hasValidatedEmail: Bool = false
    
    init(
        text: Binding<String>,
        title: String? = nil,
        placeholder: String,
        keyboardType: UIKeyboardType = .default,
        textInputAutocapitalization: TextInputAutocapitalization? = .never,
        autocorrectionDisabled: Bool = true,
        inputTransform: ((String) -> String)? = nil,
        font: FontName = .robotoRegular,
        fontSize: FontSize = .headline,
        fieldHeight: CGFloat? = nil,
        floatingLabelFontSize: FontSize? = nil,
        placeholderFontSize: FontSize? = nil,
        isMandatory: Bool = false,
        isEmailField: Bool = false,
        showError: Binding<Bool> = .constant(false),
        showFormatError: Binding<Bool> = .constant(false),
        onPasteFromKeyboard: (() -> Void)? = nil,
        @ViewBuilder trailing: () -> Trailing = { EmptyView() }
    ) {
        self._text = text
        self.title = title
        self.placeholder = placeholder
        self.keyboardType = keyboardType
        self.textInputAutocapitalization = textInputAutocapitalization
        self.autocorrectionDisabled = autocorrectionDisabled
        self.inputTransform = inputTransform
        self.font = font
        self.fontSize = fontSize
        self.fieldHeight = fieldHeight
        self.floatingLabelFontSize = floatingLabelFontSize ?? .headline
        self.placeholderFontSize = placeholderFontSize ?? fontSize
        self.isMandatory = isMandatory
        self.isEmailField = isEmailField
        self._showError = showError
        self._showFormatError = showFormatError
        self.onPasteFromKeyboard = onPasteFromKeyboard
        self.trailing = trailing()
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let title, !title.isEmpty {
                Text(title)
                    .customFont(font: .robotoBold, size: .headline)
                    .foregroundStyle(.primaryText)
                    .padding(.horizontal, DesignSystem.Spacing.xl)
            }
            
            HStack(spacing: DesignSystem.Spacing.s) {
                VStack(alignment: .leading, spacing: DesignSystem.Spacing.xxs) {
                    if !text.isEmpty {
                        HStack(spacing: 3) {
                            Text(placeholder)
                                .customFont(font: .robotoRegular, size: floatingLabelFontSize)
                                .foregroundStyle(.secondaryText)
                            
                            if isMandatory {
                                Text("*")
                                    .customFont(font: .robotoRegular, size: floatingLabelFontSize)
                                    .foregroundStyle(.primaryGreen)
                            }
                        }
                    }

                    TextField("", text: $text)
                        .customFont(font: font, size: fontSize)
                        .foregroundStyle(textColorForState)
                        .keyboardType(keyboardType)
                        .autocorrectionDisabled(autocorrectionDisabled)
                        .submitLabel(.done)
                        .focused($isFocused)
                        .tint(.primaryGreen)
                        .placeholder(when: text.isEmpty) {
                            HStack(spacing: 3) {
                                Text(placeholder)
                                    .customFont(font: font, size: placeholderFontSize)
                                    .foregroundStyle(.secondaryText)
                                
                                if isMandatory {
                                    Text("*")
                                        .customFont(font: font, size: placeholderFontSize)
                                        .foregroundStyle(.primaryGreen)
                                }
                            }
                        }
                        .onSubmit {
                            isFocused = false
                            hideKeyboard()
                        }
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
                                hasValidatedEmail = true
                                if text.isValidEmail() {
                                    showFormatError = false
                                } else {
                                    showFormatError = true
                                }
                            }
                        }
                }

                trailing
            }
            .padding(.vertical, text.isEmpty ? DesignSystem.Spacing.m : DesignSystem.Spacing.sm)
            .padding(.horizontal, DesignSystem.Spacing.m)
            .frame(height: fieldHeight, alignment: .center)
            .background(Color.primaryBackground)
            .clipShape(RoundedRectangle(cornerRadius: DesignSystem.Radius.l))
            .overlay(
                RoundedRectangle(cornerRadius: DesignSystem.Radius.l)
                    .stroke(borderColorForState, lineWidth: DesignSystem.Border.thin)
            )
            
            // Error messages
            if showError && isMandatory && text.isEmpty {
                Text("\(placeholder) is required")
                    .customFont(font: .robotoRegular, size: .footnote)
                    .foregroundStyle(.primaryRed)
                    .padding(.leading, DesignSystem.Spacing.m)
            }
            
            if showFormatError && isEmailField && (!text.isEmpty || hasValidatedEmail) {
                Text("Please enter a valid email address")
                    .customFont(font: .robotoRegular, size: .footnote)
                    .foregroundStyle(.primaryRed)
                    .padding(.leading, DesignSystem.Spacing.m)
            }
        }
        .toolbar {
            if isFocused && !hasKeyboardDoneToolbarHost {
                ToolbarItemGroup(placement: .keyboard) {
                    if let onPaste = onPasteFromKeyboard {
                        Button("Paste") {
                            onPaste()
                        }
                        .foregroundStyle(.primaryLightBlue)
                    }
                    Spacer()
                    Button("Done") {
                        isFocused = false
                        hideKeyboard()
                    }
                    .foregroundStyle(.primaryLightBlue)
                }
            }
        }
        .applyTextInputAutocapitalization(textInputAutocapitalization)
    }
    
    private var borderColorForState: Color {
        if (showError && isMandatory && text.isEmpty) || (showFormatError && isEmailField && (!text.isEmpty || hasValidatedEmail)) {
            return Color.primaryRed
        }
        return isFocused ? Color.primaryGreenBorder : Color.white.opacity(DesignSystem.Opacity.subtle)
    }
    
    private var textColorForState: Color {
        if !text.isEmpty {
            return .primaryText
        }
        return .primaryGreen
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
