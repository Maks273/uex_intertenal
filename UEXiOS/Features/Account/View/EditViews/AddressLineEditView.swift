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
            initialValue: lineType == .line1 ? viewModel.information.address1 : viewModel.information.address2
        )
    }

    var body: some View {
        AccountEditContainer(
            title: lineType.title,
            subtitle: lineType.subtitle,
            onBack: { router.pop() },
            onCancel: { router.pop() },
            onSave: {
                switch lineType {
                case .line1:
                    viewModel.updateAddress1(address)
                case .line2:
                    viewModel.updateAddress2(address)
                }
                router.pop()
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

#Preview("Change Address 1") {
    ChangeAddressLineView(viewModel: .mockNewUser(), lineType: .line1)
        .environmentObject(Router())
}

#Preview("Change Address 2") {
    ChangeAddressLineView(viewModel: .mockNewUser(), lineType: .line2)
        .environmentObject(Router())
}
