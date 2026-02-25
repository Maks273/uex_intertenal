//
//  DepositConfirmPaymentMethodBlock.swift
//  UEXiOS
//

import SwiftUI

struct DepositConfirmPaymentMethodBlock: View {
    let method: CashPaymentMethod

    private var headerLabel: String {
        switch method.type {
        case .wire, .bank: return "wire transfer"
        default: return method.title
        }
    }

    private var isWireTransfer: Bool {
        method.type == .wire || method.type == .bank
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            cardContent
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder
    private var cardContent: some View {
        let cardPadding = EdgeInsets(top: 16, leading: 20, bottom: 16, trailing: 20)
        if isWireTransfer {
            HStack(alignment: .center,spacing: 12) {
                Image(.bankIc)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 20, height: 20)
                    .foregroundStyle(Color.primaryBlue)
                Text(method.title)
                    .customFont(font: .robotoBold, size: .headline)
                    .foregroundStyle(.primaryText)
                Spacer(minLength: 0)
            }
            .padding(.vertical, 40)
            .padding(.horizontal, 54)
            .background(Color.white.opacity(0.08))
            .clipShape(RoundedRectangle(cornerRadius: 12))
        } else if let imageName = method.type.defaultPaymentMethodImageName {
            Image(imageName)
                .resizable()
                .scaledToFit()
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .padding(.horizontal, 20)
                .padding(.vertical, 25)
                .background(Color.white.opacity(0.08))
                .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }
}
