//
//  ChangeNameView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 30.01.2026.
//

import SwiftUI

struct ChangeNameView: View {
    @EnvironmentObject private var router: Router
    @ObservedObject var viewModel: AccountFlowViewModel
    @State private var firstName: String
    @State private var lastName: String

    init(viewModel: AccountFlowViewModel) {
        self.viewModel = viewModel
        _firstName = State(initialValue: viewModel.user.firstName ?? "")
        _lastName = State(initialValue: viewModel.user.lastName ?? "")
    }

    var body: some View {
        AccountEditContainer(
            title: "Change Name",
            subtitle: "Update your personal information",
            onBack: { router.pop() },
            onCancel: { router.pop() },
            onSave: {
                Task {
                    let ok = await viewModel.savePersonalInformation(
                        firstName: firstName,
                        lastName: lastName
                    )
                    if ok {
                        router.pop()
                    }
                }
            }
        ) {
            VStack(spacing: 30) {
                FormFieldView(
                    text: $firstName,
                    title: "",
                    placeholder: "First Name",
                    textInputAutocapitalization: .words,
                    inputTransform: { $0.ensuringLeadingCapitalLetter() },
                    fontSize: .headline,
                    fieldHeight: 60,
                    floatingLabelFontSize: .footnote,
                    placeholderFontSize: .headline
                )

                FormFieldView(
                    text: $lastName,
                    title: "",
                    placeholder: "Last Name",
                    textInputAutocapitalization: .words,
                    inputTransform: { $0.ensuringLeadingCapitalLetter() },
                    fontSize: .headline,
                    fieldHeight: 60,
                    floatingLabelFontSize: .footnote,
                    placeholderFontSize: .headline
                )
            }
        }
    }
}

