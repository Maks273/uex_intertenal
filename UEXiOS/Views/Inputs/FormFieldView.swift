//
//  FormFieldView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 22.01.2026.
//

import SwiftUI

struct FormFieldView<Trailing: View>: View {
    @Binding var text: String
    let title: String?
    let placeholder: String
    var keyboardType: UIKeyboardType = .default
    var textInputAutocapitalization: TextInputAutocapitalization? = .never
    var autocorrectionDisabled: Bool = true
    var font: FontName = .robotoRegular
    var fontSize: FontSize = .headline
    var fieldHeight: CGFloat?
    var floatingLabelFontSize: FontSize
    var placeholderFontSize: FontSize
    let trailing: Trailing
    
    @FocusState private var isFocused: Bool
    
    init(
        text: Binding<String>,
        title: String? = nil,
        placeholder: String,
        keyboardType: UIKeyboardType = .default,
        textInputAutocapitalization: TextInputAutocapitalization? = .never,
        autocorrectionDisabled: Bool = true,
        font: FontName = .robotoRegular,
        fontSize: FontSize = .headline,
        fieldHeight: CGFloat? = nil,
        floatingLabelFontSize: FontSize? = nil,
        placeholderFontSize: FontSize? = nil,
        @ViewBuilder trailing: () -> Trailing = { EmptyView() }
    ) {
        self._text = text
        self.title = title
        self.placeholder = placeholder
        self.keyboardType = keyboardType
        self.textInputAutocapitalization = textInputAutocapitalization
        self.autocorrectionDisabled = autocorrectionDisabled
        self.font = font
        self.fontSize = fontSize
        self.fieldHeight = fieldHeight
        self.floatingLabelFontSize = floatingLabelFontSize ?? .headline
        self.placeholderFontSize = placeholderFontSize ?? fontSize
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
                        Text(placeholder)
                            .customFont(font: .robotoRegular, size: floatingLabelFontSize)
                            .foregroundStyle(.secondaryText)
                    }

                    TextField("", text: $text)
                        .customFont(font: font, size: fontSize)
                        .foregroundStyle(isFocused ? .primaryGreen : .primaryText)
                        .keyboardType(keyboardType)
                        .autocorrectionDisabled(autocorrectionDisabled)
                        .submitLabel(.done)
                        .focused($isFocused)
                        .tint(.primaryGreen)
                        .placeholder(when: text.isEmpty) {
                            Text(placeholder)
                                .customFont(font: font, size: placeholderFontSize)
                                .foregroundStyle(.secondaryText)
                        }
                        .onSubmit {
                            isFocused = false
                            hideKeyboard()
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
                    .stroke(isFocused ? Color.primaryGreenBorder : Color.white.opacity(DesignSystem.Opacity.subtle), lineWidth: DesignSystem.Border.thin)
            )
        }
        .toolbar {
            if isFocused {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") {
                        isFocused = false
                        hideKeyboard()
                    }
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

