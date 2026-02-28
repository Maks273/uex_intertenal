//
//  SecuredTextFieldView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 17.03.2025.
//

import SwiftUI

protocol SecuredTextFieldParentProtocol {
    var hideKeyboard: (() -> Void)? { get set }
    var toggleSecure: ((_ isSecure: Bool) -> Void)? { get set }
}

struct SecuredTextFieldView: View {

    enum Opacity: Double {
        case hide = 0.0
        case show = 1.0

        mutating func toggle() {
            switch self {
            case .hide:
                self = .show
            case .show:
                self = .hide
            }
        }
    }
    
    enum Field: Hashable {
        case showPasswordField
        case hidePasswordField
    }

    @Binding var text: String
    @State var parent: SecuredTextFieldParentProtocol
    var placeholder: String
    var isMandatory: Bool = false
    @FocusState private var focusedField: Field?
    @State private var hidePasswordFieldOpacity = Opacity.show
    @State private var showPasswordFieldOpacity = Opacity.hide

    var body: some View {
        VStack {
            ZStack(alignment: .trailing) {
                securedTextField
            }
        }
        .onAppear {
            self.parent.hideKeyboard = hideKeyboard
            self.parent.toggleSecure = toggleSecure
        }
    }

    var securedTextField: some View {
        Group {
            SecureField("", text: $text)
                .textInputAutocapitalization(.never)
                .keyboardType(.asciiCapable)
                .autocorrectionDisabled(true)
                .customFont(font: .robotoRegular, size: .headline)
                .foregroundStyle(.primaryText)
                .placeholder(when: text.isEmpty && focusedField == nil) {
                    HStack(spacing: 3) {
                        Text(placeholder)
                            .foregroundStyle(.tertiaryText)
                        
                        if isMandatory {
                            Text("*")
                                .foregroundStyle(.primaryGreen)
                        }
                    }
                    .customFont(font: .robotoRegular, size: .headline)
                }
                .focused($focusedField, equals: .hidePasswordField)
                .opacity(hidePasswordFieldOpacity.rawValue)

            TextField("", text: $text)
                .textInputAutocapitalization(.never)
                .keyboardType(.asciiCapable)
                .autocorrectionDisabled(true)
                .customFont(font: .robotoRegular, size: .headline)
                .foregroundStyle(.primaryText)
                .placeholder(when: text.isEmpty && focusedField == nil) {
                    HStack(spacing: 3) {
                        Text(placeholder)
                            .foregroundStyle(.tertiaryText)
                        
                        if isMandatory {
                            Text("*")
                                .foregroundStyle(.primaryGreen)
                        }
                    }
                    .customFont(font: .robotoRegular, size: .headline)
                }
                .focused($focusedField, equals: .showPasswordField)
                .opacity(showPasswordFieldOpacity.rawValue)
        }
        .padding(.trailing, 32)
    }

    func hideKeyboard() {
        self.focusedField = nil
    }
    
    func toggleSecure(_ isSecure: Bool) {
        focusedField = isSecure ? .hidePasswordField : .showPasswordField
        hidePasswordFieldOpacity.toggle()
        showPasswordFieldOpacity.toggle()
    }
}

