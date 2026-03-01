//
//  DecimalPadTextFieldWithDone.swift
//  UEXiOS
//
//

import SwiftUI
import UIKit

struct DecimalPadTextFieldWithDone: UIViewRepresentable {
    @Binding var text: String
    var placeholder: String = "0"
    var onDone: (() -> Void)?
    var onAmountChange: ((String, String) -> Void)?
    @Binding var previousAmount: String

    class Coordinator: NSObject, UITextFieldDelegate {
        @Binding var text: String
        var onDone: (() -> Void)?
        var onAmountChange: ((String, String) -> Void)?
        var previousAmount: Binding<String>

        init(text: Binding<String>, previousAmount: Binding<String>, onDone: (() -> Void)?, onAmountChange: ((String, String) -> Void)?) {
            _text = text
            self.previousAmount = previousAmount
            self.onDone = onDone
            self.onAmountChange = onAmountChange
        }

        func textFieldDidChangeSelection(_ textField: UITextField) {
            let newValue = textField.text ?? ""
            text = newValue
            onAmountChange?(previousAmount.wrappedValue, newValue)
            previousAmount.wrappedValue = newValue
        }

        @objc func doneTapped() {
            onDone?()
            UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        }
        
        func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
            if string.isEmpty { return true }
            let current = textField.text ?? ""
            
            guard let swiftRange = Range(range, in: current) else { return false }
            
            var newText = current.replacingCharacters(in: swiftRange, with: string)
            newText = newText.replacingOccurrences(of: ",", with: ".")
            let allowed = CharacterSet(charactersIn: "0123456789.")
            
            if newText.rangeOfCharacter(from: allowed.inverted) != nil {
                return false
            }

            if newText.filter({ $0 == "." }).count > 1 {
                return false
            }

            textField.text = newText
            text = newText
            previousAmount.wrappedValue = newText
            onAmountChange?(previousAmount.wrappedValue, newText)

            return false
        }
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(text: $text, previousAmount: $previousAmount, onDone: onDone, onAmountChange: onAmountChange)
    }

    func makeUIView(context: Context) -> UITextField {
        let field = UITextField()
        field.keyboardType = .decimalPad
        field.delegate = context.coordinator
        field.textAlignment = .right
        field.font = UIFont(name: "Roboto-Bold", size: 17)
        field.textColor = .primaryText
        field.placeholder = placeholder

        field.setContentHuggingPriority(.defaultLow, for: .horizontal)
        field.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)

        // Optional: keep long numbers readable without pushing layout
        field.adjustsFontSizeToFitWidth = true
        field.minimumFontSize = 10

        let toolbar = UIToolbar()
        toolbar.sizeToFit()
        let spacer = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
        let done = UIBarButtonItem(title: "Done", style: .done, target: context.coordinator, action: #selector(Coordinator.doneTapped))
        toolbar.items = [spacer, done]
        field.inputAccessoryView = toolbar

        return field
    }

    func updateUIView(_ uiView: UITextField, context: Context) {
        context.coordinator.onDone = onDone
        context.coordinator.onAmountChange = onAmountChange
        if uiView.text != text { uiView.text = text }
        uiView.placeholder = placeholder
    }

    func sizeThatFits(_ proposal: ProposedViewSize, uiView: UITextField, context: Context) -> CGSize? {
        let width = proposal.width ?? uiView.intrinsicContentSize.width
        return CGSize(width: width, height: 55) // match your row height
    }
}
