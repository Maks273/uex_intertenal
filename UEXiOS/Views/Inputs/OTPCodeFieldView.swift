//
//  OTPCodeFieldView.swift
//  UEXiOS
//
//  Pure SwiftUI OTP field: one hidden TextField for input, 6 visible cells.
//  Paste works natively; single first responder avoids keyboard thrashing.
//  Supports digits-only or alphanumeric (A–Z, 0–9, uppercase).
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

    var body: some View {
        ZStack(alignment: .leading) {
            hiddenTextField
            HStack(spacing: 12) {
                ForEach(0..<otpCodeLength, id: \.self) { index in
                    cellView(index: index)
                        .frame(height: 50)
                }
            }
        }
        .toolbar {
            if addKeyboardToolbar {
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
        let isActive = isFocused && index == activeCellIndex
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
                isFocused = true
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


