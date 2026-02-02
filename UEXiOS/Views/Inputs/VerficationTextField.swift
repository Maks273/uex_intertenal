//
//  VerficationTextField.swift
//  UEXiOS
//
//  Created by Maks Paidych on 17.03.2025.
//

import SwiftUI

struct VerficationTextField: UIViewRepresentable {
    @Binding var text: String
    var isFirstResponder: Bool
    let onChanged: (String) -> Void
    var onDelete: (() -> Void)
    var onDone: (() -> Void)?

    class Coordinator: NSObject, UITextFieldDelegate {
        @Binding var text: String
        var onDelete: (() -> Void)
        let onChanged: (String) -> Void
        var onDone: (() -> Void)?
        
        private lazy var toolbar: UIToolbar = {
            let toolbar = UIToolbar()
            toolbar.sizeToFit()
            
            let flexibleSpace = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
            let doneButton = UIBarButtonItem(title: "Done", style: .done, target: self, action: #selector(doneButtonTapped))
            
            toolbar.items = [flexibleSpace, doneButton]
            return toolbar
        }()

        init(text: Binding<String>, onChanged: @escaping (String) -> Void, onDelete: @escaping (() -> Void), onDone: (() -> Void)? = nil) {
            _text = text
            self.onChanged = onChanged
            self.onDelete = onDelete
            self.onDone = onDone
        }

        func textFieldDidChangeSelection(_ textField: UITextField) {
            self.text = textField.text ?? ""
            self.onChanged(textField.text ?? "")
        }

        func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
            if string.isEmpty {
                textField.text = ""
                self.onDelete()
                return false
            }
            if string.count == 1 {
                textField.text = string
                self.text = string
                self.onChanged(string)
                return false
            }

            return true
        }
        
        @objc func doneButtonTapped() {
            onDone?()
        }
        
        func setupTextField(_ textField: UITextField) {
            textField.inputAccessoryView = toolbar
        }
    }

    func makeCoordinator() -> VerficationTextField.Coordinator {
        return Coordinator(text: $text, onChanged: onChanged, onDelete: onDelete, onDone: onDone)
    }

    func makeUIView(context: UIViewRepresentableContext<VerficationTextField>) -> UITextField {
        let textField = UITextField(frame: .zero)
        textField.keyboardType = .numberPad
        textField.delegate = context.coordinator
        context.coordinator.setupTextField(textField)
        textField.textAlignment = .center
        textField.layer.cornerRadius = 12
        textField.layer.borderWidth = 1
        textField.layer.borderColor = UIColor.white.withAlphaComponent(0.1).cgColor
        textField.font = UIFont(name: "Roboto-Bold", size: 16)
        textField.textColor = .primaryText
        return textField
    }

    func updateUIView(_ uiView: UITextField, context: UIViewRepresentableContext<VerficationTextField>) {
        uiView.text = text
        uiView.layer.borderColor = isFirstResponder ? UIColor.primaryGreen.cgColor : UIColor.white.withAlphaComponent(0.1).cgColor
        
        if isFirstResponder {
            uiView.becomeFirstResponder()
        }
    }
}
