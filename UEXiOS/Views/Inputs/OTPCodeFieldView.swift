//
//  OTPCodeFieldView.swift
//  UEXiOS
//
//  Pure SwiftUI OTP field: one hidden TextField for input, 6 visible cells.
//  Paste works natively; single first responder avoids keyboard thrashing.
//  Supports digits-only or alphanumeric (A–Z, 0–9, uppercase).
//  When addKeyboardToolbar is true, uses UIKit inputAccessoryView so Paste/Done appear above keyboard for all keyboard types.
//

import SwiftUI
import UIKit

private let otpCodeLength = 6

struct OTPCodeFieldView: View {
    @Binding var code: String
    var allowsAlphanumeric: Bool = false
    /// When false, keyboard toolbar (Paste / Done) is not added. Use when overlay is shown so only one toolbar appears.
    var addKeyboardToolbar: Bool = true
    var onDone: (() -> Void)?

    @FocusState private var isFocused: Bool
    @State private var accessoryFocus: Bool = false
    @State private var requestAccessoryFocus: Bool = false

    private var isFocusedValue: Bool {
        addKeyboardToolbar ? accessoryFocus : isFocused
    }

    var body: some View {
        ZStack(alignment: .leading) {
            if addKeyboardToolbar {
                OTPHiddenFieldWithAccessory(
                    code: $code,
                    allowsAlphanumeric: allowsAlphanumeric,
                    onDone: onDone,
                    isFocused: $accessoryFocus,
                    requestFocus: requestAccessoryFocus,
                    onFocusConsumed: { requestAccessoryFocus = false },
                    onResignRequested: { requestAccessoryFocus = false }
                )
                .frame(width: 1, height: 1)
                .opacity(0.01)
            } else {
                hiddenTextField
            }
            HStack(spacing: 12) {
                ForEach(0..<otpCodeLength, id: \.self) { index in
                    cellView(index: index)
                        .frame(height: 50)
                }
            }
        }
        .toolbar {
            if addKeyboardToolbar == false {
                ToolbarItemGroup(placement: .keyboard) {
                    Button("Paste") {
                        if let pb = UIPasteboard.general.string, !pb.isEmpty {
                            code = filterOTPCode(pb, alphanumeric: allowsAlphanumeric, maxLength: otpCodeLength)
                        }
                    }
                    .foregroundStyle(.primaryLightBlue)
                    Spacer()
                    Button("Done") {
                        isFocused = false
                        onDone?()
                    }
                    .foregroundStyle(.primaryLightBlue)
                }
            }
        }
    }

    private var hiddenTextField: some View {
        TextField("", text: $code)
            .keyboardType(allowsAlphanumeric ? .asciiCapable : .numberPad)
            .textInputAutocapitalization(allowsAlphanumeric ? .characters : .never)
            .autocorrectionDisabled()
            .textContentType(.oneTimeCode)
            .focused($isFocused)
            .frame(width: 1, height: 1)
            .opacity(0.01)
    }

    /// Index of the cell where the next character is entered (green border when focused).
    private var activeCellIndex: Int {
        min(code.count, otpCodeLength - 1)
    }

    private func cellView(index: Int) -> some View {
        let char = code.count > index
            ? String(code[code.index(code.startIndex, offsetBy: index)])
            : ""
        let isActive = isFocusedValue && index == activeCellIndex
        return Text(char)
            .customFont(font: .robotoBold, size: .headline)
            .foregroundStyle(.primaryText)
            .frame(maxWidth: .infinity)
            .frame(height: 48)
            .background(Color.white.opacity(0.08))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay {
                RoundedRectangle(cornerRadius: 12)
                    .stroke(
                        isActive ? Color.primaryGreen : Color.white.opacity(0.1),
                        lineWidth: 1
                    )
            }
            .contentShape(Rectangle())
            .onTapGesture {
                if addKeyboardToolbar {
                    requestAccessoryFocus = true
                } else {
                    isFocused = true
                }
            }
    }
}

// MARK: - UIKit hidden field with inputAccessoryView (Paste / Done above keyboard)

private struct OTPHiddenFieldWithAccessory: UIViewRepresentable {
    @Binding var code: String
    var allowsAlphanumeric: Bool
    var onDone: (() -> Void)?
    @Binding var isFocused: Bool
    var requestFocus: Bool
    var onFocusConsumed: () -> Void
    var onResignRequested: () -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(
            code: $code,
            allowsAlphanumeric: allowsAlphanumeric,
            onDone: onDone,
            onFocusChange: { isFocused = $0 },
            onFocusConsumed: onFocusConsumed,
            onResignRequested: onResignRequested
        )
    }

    func makeUIView(context: Context) -> UITextField {
        let field = UITextField()
        context.coordinator.textField = field
        field.keyboardType = allowsAlphanumeric ? .asciiCapable : .numberPad
        field.autocapitalizationType = allowsAlphanumeric ? .allCharacters : .none
        field.autocorrectionType = .no
        field.textContentType = .oneTimeCode
        field.delegate = context.coordinator
        field.tintColor = .clear
        field.textColor = .clear
        field.backgroundColor = .clear

        let toolbar = UIToolbar()
        toolbar.sizeToFit()
        toolbar.tintColor = UIColor(named: "PrimaryLightBlue") ?? .systemBlue
        let paste = UIBarButtonItem(title: "Paste", style: .plain, target: context.coordinator, action: #selector(Coordinator.pasteTapped))
        let spacer = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
        let done = UIBarButtonItem(title: "Done", style: .done, target: context.coordinator, action: #selector(Coordinator.doneTapped))
        toolbar.items = [paste, spacer, done]
        field.inputAccessoryView = toolbar

        return field
    }

    func updateUIView(_ uiView: UITextField, context: Context) {
        context.coordinator.code = $code
        context.coordinator.onDone = onDone
        context.coordinator.onFocusConsumed = onFocusConsumed
        context.coordinator.onResignRequested = onResignRequested
        if uiView.text != code {
            uiView.text = code
        }
        // Keep keyboard type in sync: 2FA = numberPad only, email = default (asciiCapable)
        uiView.keyboardType = allowsAlphanumeric ? .asciiCapable : .numberPad
        uiView.autocapitalizationType = allowsAlphanumeric ? .allCharacters : .none
        if requestFocus, !uiView.isFirstResponder {
            uiView.becomeFirstResponder()
            onFocusConsumed()
        }
    }

    class Coordinator: NSObject, UITextFieldDelegate {
        var code: Binding<String>
        let allowsAlphanumeric: Bool
        var onDone: (() -> Void)?
        let onFocusChange: (Bool) -> Void
        var onFocusConsumed: (() -> Void)?
        var onResignRequested: (() -> Void)?
        weak var textField: UITextField?

        init(code: Binding<String>, allowsAlphanumeric: Bool, onDone: (() -> Void)?, onFocusChange: @escaping (Bool) -> Void, onFocusConsumed: @escaping () -> Void, onResignRequested: @escaping () -> Void) {
            self.code = code
            self.allowsAlphanumeric = allowsAlphanumeric
            self.onDone = onDone
            self.onFocusChange = onFocusChange
            self.onFocusConsumed = onFocusConsumed
            self.onResignRequested = onResignRequested
        }

        func textFieldDidBeginEditing(_ textField: UITextField) {
            onFocusChange(true)
        }

        func textFieldDidEndEditing(_ textField: UITextField) {
            onFocusChange(false)
        }

        func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
            let current = textField.text ?? ""
            let updated = (current as NSString).replacingCharacters(in: range, with: string)
            code.wrappedValue = filterOTPCode(updated, alphanumeric: allowsAlphanumeric, maxLength: otpCodeLength)
            textField.text = code.wrappedValue
            return false
        }

        @objc func pasteTapped() {
            guard let pb = UIPasteboard.general.string, !pb.isEmpty else { return }
            let filtered = filterOTPCode(pb, alphanumeric: allowsAlphanumeric, maxLength: otpCodeLength)
            code.wrappedValue = filtered
            textField?.text = filtered
        }

        @objc func doneTapped() {
            onResignRequested?()
            DispatchQueue.main.async { [weak self] in
                self?.textField?.resignFirstResponder()
                self?.onDone?()
            }
        }
    }
}

// MARK: - Filter helper for parent binding

func filterOTPCode(_ string: String, alphanumeric: Bool, maxLength: Int = 6) -> String {
    if alphanumeric {
        let filtered = String(string.unicodeScalars.filter { CharacterSet.alphanumerics.contains($0) })
        return String(filtered.uppercased().prefix(maxLength))
    }
    return String(string.filter { $0.isNumber }.prefix(maxLength))
}

// MARK: - Preview

#Preview("OTP Code Field") {
    struct PreviewWrapper: View {
        enum Mode: String, CaseIterable {
            case digits = "Digits only"
            case alphanumeric = "Letters + digits"
            case withValue = "With value (12A)"
        }
        @State private var code = ""
        @State private var mode: Mode = .digits

        var body: some View {
            VStack(spacing: 20) {
                Picker("Mode", selection: $mode) {
                    ForEach(Mode.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)

                OTPCodeFieldView(
                    code: $code,
                    allowsAlphanumeric: mode == .digits ? false : true
                )
                .padding(.horizontal)

                if !code.isEmpty {
                    Text("Code: \(code)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .padding()
            .background(Color.primaryBackground)
            .onChange(of: mode) { _, newMode in
                if newMode == .withValue { code = "12A" } else { code = "" }
            }
            .onAppear {
                if mode == .withValue { code = "12A" }
            }
        }
    }
    return PreviewWrapper()
}


