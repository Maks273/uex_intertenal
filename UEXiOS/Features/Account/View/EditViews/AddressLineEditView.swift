//
//  AddressLineEditView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 30.01.2026.
//

import SwiftUI

enum AddressLineType {
    case line1
    case line2

    var title: String {
        switch self {
        case .line1:
            return "Change Address 1"
        case .line2:
            return "Change Address 2"
        }
    }

    var subtitle: String {
        switch self {
        case .line1:
            return "Street address used for your account"
        case .line2:
            return "Additional address information"
        }
    }

    var placeholder: String {
        switch self {
        case .line1:
            return "Address Line 1"
        case .line2:
            return "Address Line 2"
        }
    }
}

struct ChangeAddressLineView: View {
    @EnvironmentObject private var router: Router
    @ObservedObject var viewModel: AccountFlowViewModel
    let lineType: AddressLineType
    @State private var address: String

    init(viewModel: AccountFlowViewModel, lineType: AddressLineType) {
        self.viewModel = viewModel
        self.lineType = lineType
        _address = State(
            initialValue: (lineType == .line1 ? viewModel.user.profile?.address1 : viewModel.user.profile?.address2) ?? ""
        )
    }

    var body: some View {
        AccountEditContainer(
            title: lineType.title,
            subtitle: lineType.subtitle,
            onBack: { router.pop() },
            onCancel: { router.pop() },
            onSave: {
                Task {
                    let ok: Bool
                    switch lineType {
                    case .line1:
                        ok = await viewModel.savePersonalInformation(address1: address)
                    case .line2:
                        ok = await viewModel.savePersonalInformation(address2: address)
                    }
                    if ok {
                        router.pop()
                    }
                }
            }
        ) {
            FormFieldView(
                text: $address,
                title: "",
                placeholder: lineType.placeholder,
                fontSize: .headline,
                fieldHeight: 60,
                floatingLabelFontSize: .footnote,
                placeholderFontSize: .headline
            )
        }
    }
}
