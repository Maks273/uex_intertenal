//
//  ChangePhoneView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 30.01.2026.
//

import SwiftUI

struct ChangePhoneView: View {
    @EnvironmentObject private var router: Router
    @ObservedObject var viewModel: AccountFlowViewModel
    @State private var phone: String

    init(viewModel: AccountFlowViewModel) {
        self.viewModel = viewModel
        _phone = State(initialValue: viewModel.information.phone)
    }

    var body: some View {
        AccountEditContainer(
            title: "Change Phone",
            subtitle: "Change the phone number linked to your account",
            onBack: { router.pop() },
            onCancel: { router.pop() },
            onSave: {
                viewModel.updatePhone(phone)
                router.pop()
            }
        ) {
            FormFieldView(
                text: $phone,
                title: "",
                placeholder: "Phone",
                keyboardType: .phonePad,
                fontSize: .headline,
                fieldHeight: 60,
                floatingLabelFontSize: .footnote,
                placeholderFontSize: .headline
            )
        }
    }
}


#Preview("Change Phone") {
    ChangePhoneView(viewModel: .mockNewUser())
        .environmentObject(Router())
}
