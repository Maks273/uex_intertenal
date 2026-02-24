//
//  AmountInputFieldView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 23.01.2026.
//

import SwiftUI

struct AmountInputFieldView<TrailingContent: View>: View {
    @Binding var amountText: String
    let title: String?
    let currencyCode: String?
    let fieldHeight: CGFloat?
    let showsMaxButton: Bool
    let onMax: () -> Void
    @ViewBuilder let trailingContent: () -> TrailingContent

    init(
        amountText: Binding<String>,
        title: String? = nil,
        currencyCode: String? = nil,
        fieldHeight: CGFloat? = nil,
        showsMaxButton: Bool = true,
        onMax: @escaping () -> Void,
        @ViewBuilder trailingContent: @escaping () -> TrailingContent
    ) {
        self._amountText = amountText
        self.title = title
        self.currencyCode = currencyCode
        self.fieldHeight = fieldHeight
        self.showsMaxButton = showsMaxButton
        self.onMax = onMax
        self.trailingContent = trailingContent
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let title {
                Text(title)
                    .customFont(font: .robotoRegular, size: .headline)
                    .foregroundStyle(.secondaryText)
            }

            FormFieldView(
                text: $amountText,
                placeholder: "Amount",
                keyboardType: .decimalPad,
                textInputAutocapitalization: nil,
                autocorrectionDisabled: true,
                inputTransform: { raw in
                    let noWhitespace = String(raw.filter { !$0.isWhitespace })
                    let allowed = noWhitespace.filter { ch in
                        ch.isNumber || ch == "." || ch == ","
                    }
                    var result = ""
                    var hasDot = false
                    for ch in allowed {
                        if ch == "." {
                            if hasDot { continue }
                            hasDot = true
                        }
                        result.append(ch)
                    }
                    if result.hasPrefix(".") {
                        result = "0" + result
                    }
                    return result
                },
                fieldHeight: fieldHeight
            ) {
                if showsMaxButton {
                    Button {
                        onMax()
                    } label: {
                        Text("Max")
                            .customFont(font: .robotoRegular, size: .headline)
                            .foregroundStyle(.primaryBlue)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(Color.white.opacity(0.05))
                            .clipShape(RoundedRectangle(cornerRadius: 15))
                            .overlay(
                                RoundedRectangle(cornerRadius: 15)
                                    .stroke(Color.white.opacity(0.08), lineWidth: 1)
                            )
                    }
                }

                if let code = currencyCode, !code.isEmpty {
                    Text(code)
                        .customFont(font: .robotoRegular, size: .headline)
                        .foregroundStyle(.primaryText)
                }

                trailingContent()
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

extension AmountInputFieldView where TrailingContent == EmptyView {
    init(
        amountText: Binding<String>,
        title: String? = nil,
        currencyCode: String? = nil,
        fieldHeight: CGFloat? = nil,
        showsMaxButton: Bool = true,
        onMax: @escaping () -> Void
    ) {
        self.init(amountText: amountText, title: title, currencyCode: currencyCode, fieldHeight: fieldHeight, showsMaxButton: showsMaxButton, onMax: onMax, trailingContent: { EmptyView() })
    }

    /// Overload so call sites passing a non-optional String (e.g. currencyCode: viewModel.selectedCurrencyCode) resolve and link correctly.
    init(
        amountText: Binding<String>,
        title: String? = nil,
        currencyCode: String,
        fieldHeight: CGFloat? = nil,
        showsMaxButton: Bool = true,
        onMax: @escaping () -> Void
    ) {
        self.init(amountText: amountText, title: title, currencyCode: currencyCode as String?, fieldHeight: fieldHeight, showsMaxButton: showsMaxButton, onMax: onMax, trailingContent: { EmptyView() })
    }
}

#Preview("Amount input") {
    struct PreviewWrapper: View {
        @State private var amountText = "100.50"
        var body: some View {
            AmountInputFieldView(
                amountText: $amountText,
                title: "Amount",
                currencyCode: "",
                onMax: { amountText = "5000" }
            )
            .padding()
        }
    }
    return PreviewWrapper()
}
