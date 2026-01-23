//
//  AmountInputFieldView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 23.01.2026.
//

import SwiftUI

struct AmountInputFieldView: View {
    @Binding var amountText: String
    let title: String?
    let currencyCode: String
    let onMax: () -> Void
    
    init(
        amountText: Binding<String>,
        title: String? = nil,
        currencyCode: String,
        onMax: @escaping () -> Void
    ) {
        self._amountText = amountText
        self.title = title
        self.currencyCode = currencyCode
        self.onMax = onMax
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
                textInputAutocapitalization: nil
            ) {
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
                
                if !currencyCode.isEmpty {
                    Text(currencyCode)
                        .customFont(font: .robotoRegular, size: .headline)
                        .foregroundStyle(.primaryText)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

