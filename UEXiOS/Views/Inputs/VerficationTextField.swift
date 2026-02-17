//
//  VerficationTextField.swift
//  UEXiOS
//
//  Created by Maks Paidych on 17.03.2025.
//

import SwiftUI
import UIKit

private let emptyFieldPlaceholder = "\u{200B}"

struct VerficationTextField: UIViewRepresentable {
    @Binding var text: String
    var isFirstResponder: Bool
    var suppressRefocus: Bool = false
    var allowPasteboardCheck: Bool = false
    let onChanged: (String) -> Void
    var onDelete: ((Bool) -> Void)
    var onDone: (() -> Void)?
    var onPaste: ((String) -> Void)?

    class Coordinator: NSObject, UITextFieldDelegate {
        @Binding var text: String
        var onDelete: ((Bool) -> Void)
        let onChanged: (String) -> Void
        var onDone: (() -> Void)?
        var onPaste: ((String) -> Void)?
        var allowPasteboardCheck: Bool = false
        weak var textField: UITextField?

        init(
            text: Binding<String>,
            onChanged: @escaping (String) -> Void,
            onDelete: @escaping ((Bool) -> Void),
            onDone: (() -> Void)?,
            onPaste: ((String) -> Void)?
        ) {
            _text = text
            self.onChanged = onChanged
            self.onDelete = onDelete
            self.onDone = onDone
            self.onPaste = onPaste
        }

        func textFieldDidChangeSelection(_ textField: UITextField) {
            let raw = textField.text ?? ""
            let value = raw == emptyFieldPlaceholder ? "" : raw
            if value.isEmpty {
                DispatchQueue.main.async { [weak self] in
                    self?.text = value
                }
            } else {
                text = value
                onChanged(value)
            }
        }

        func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
            if string.isEmpty {
                let raw = textField.text ?? ""
                let isEmptyOrPlaceholder = raw.isEmpty || raw == emptyFieldPlaceholder
                if !isEmptyOrPlaceholder {
                    textField.text = ""
                } else if raw == emptyFieldPlaceholder {
                    textField.text = ""
                }
                DispatchQueue.main.async { [weak self] in
                    guard let self = self else { return }
                    if !isEmptyOrPlaceholder {
                        self.text = ""
                    } else if raw == emptyFieldPlaceholder {
                        self.text = ""
                    }
                    self.onDelete(isEmptyOrPlaceholder)
                }
                return false
            }
            if string.count == 1 {
                let digit = string.filter { $0.isNumber }
                if digit.isEmpty { return false }
                let currentText = (textField.text ?? "").replacingOccurrences(of: emptyFieldPlaceholder, with: "")
                if currentText.isEmpty, range.location == 0, range.length == 0, allowPasteboardCheck, let onPaste = onPaste {
                    let digitToUse = digit
                    DispatchQueue.main.async { [weak self] in
                        guard let self = self else { return }
                        if let pb = UIPasteboard.general.string {
                            let digitsOnly = String(pb.filter { $0.isNumber })
                            if digitsOnly.count >= 6 {
                                onPaste(String(digitsOnly.prefix(6)))
                                UIPasteboard.general.string = ""
                                return
                            }
                            if digitsOnly.count == 5 {
                                onPaste(digitToUse + digitsOnly)
                                UIPasteboard.general.string = ""
                                return
                            }
                        }
                        textField.text = digitToUse
                        self.text = digitToUse
                        self.onChanged(digitToUse)
                    }
                    return false
                }
                let existing = (textField.text ?? "").replacingOccurrences(of: emptyFieldPlaceholder, with: "")
                textField.text = digit
                text = digit
                onChanged(digit)
                return false
            }
            let digits = string.filter { $0.isNumber }
            if !digits.isEmpty, let onPaste = onPaste {
                onPaste(digits)
                return false
            }
            if !digits.isEmpty {
                let first = String(digits.prefix(1))
                textField.text = first
                text = first
                onChanged(first)
                return false
            }
            return true
        }

        @objc func doneTapped() {
            onDone?()
            DispatchQueue.main.async { [weak self] in
                self?.textField?.resignFirstResponder()
                UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
            }
        }
    }

    func makeCoordinator() -> Coordinator {
        let c = Coordinator(text: $text, onChanged: onChanged, onDelete: onDelete, onDone: onDone, onPaste: onPaste)
        c.allowPasteboardCheck = allowPasteboardCheck
        return c
    }

    func makeUIView(context: Context) -> UITextField {
        let field = UITextField(frame: .zero)
        field.keyboardType = .numberPad
        field.delegate = context.coordinator
        field.textAlignment = .center
        field.font = UIFont(name: "Roboto-Bold", size: 16)
        field.textColor = .primaryText
        field.layer.cornerRadius = 12
        field.layer.borderWidth = 1
        field.layer.borderColor = UIColor.white.withAlphaComponent(0.1).cgColor

        let toolbar = UIToolbar()
        toolbar.sizeToFit()
        let spacer = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
        let done = UIBarButtonItem(title: "Done", style: .done, target: context.coordinator, action: #selector(Coordinator.doneTapped))
        toolbar.items = [spacer, done]
        field.inputAccessoryView = toolbar

        context.coordinator.textField = field
        return field
    }

    func updateUIView(_ uiView: UITextField, context: Context) {
        let c = context.coordinator
        c.onDelete = onDelete
        c.onDone = onDone
        c.onPaste = onPaste
        c.allowPasteboardCheck = allowPasteboardCheck
        c.textField = uiView
        if let toolbar = uiView.inputAccessoryView as? UIToolbar, let doneItem = toolbar.items?.last {
            doneItem.target = c
            doneItem.action = #selector(Coordinator.doneTapped)
        }

        if text.isEmpty && isFirstResponder {
            if uiView.text != emptyFieldPlaceholder {
                uiView.text = emptyFieldPlaceholder
            }
        } else if uiView.text != text {
            uiView.text = text
        }
        uiView.layer.borderColor = isFirstResponder ? UIColor.primaryGreen.cgColor : UIColor.white.withAlphaComponent(0.1).cgColor

        if suppressRefocus {
            if uiView.isFirstResponder {
                uiView.resignFirstResponder()
            }
        } else if isFirstResponder {
            if !uiView.isFirstResponder {
                uiView.becomeFirstResponder()
            }
        } else if uiView.isFirstResponder {
            uiView.resignFirstResponder()
        }
    }
}
