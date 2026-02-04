//
//  ChangeStateView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 30.01.2026.
//

import SwiftUI


struct ChangeStateView: View {
    @EnvironmentObject private var router: Router
    @ObservedObject var viewModel: AccountFlowViewModel
    @State private var state: String

    init(viewModel: AccountFlowViewModel) {
        self.viewModel = viewModel
        _state = State(initialValue: viewModel.user.profile?.state ?? "")
    }

    var body: some View {
        
        AccountEditContainer(
            title: "Change State",
            subtitle: "Helps determine available services",
            onBack: { router.pop() },
            onCancel: { router.pop() },
            onSave: {
                Task {
                    let ok = await viewModel.savePersonalInformation(state: state)
                    if ok {
                        router.pop()
                    }
                }
            }
        ) {
            FormFieldView(
                text: $state,
                title: "",
                placeholder: "State",
                fontSize: .headline,
                fieldHeight: 60,
                floatingLabelFontSize: .footnote,
                placeholderFontSize: .headline
            )
        }
    }
}

