//
//  ChangeCityView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 30.01.2026.
//

import SwiftUI


struct ChangeCityView: View {
    @EnvironmentObject private var router: Router
    @ObservedObject var viewModel: AccountFlowViewModel
    @State private var city: String

    init(viewModel: AccountFlowViewModel) {
        self.viewModel = viewModel
        _city = State(initialValue: viewModel.user.profile?.city ?? "")
    }

    var body: some View {
        AccountEditContainer(
            title: "Change City",
            subtitle: "Helps us personalize your experience",
            onBack: { router.pop() },
            onCancel: { router.pop() },
            onSave: {
                Task {
                    let ok = await viewModel.savePersonalInformation(city: city)
                    if ok {
                        router.pop()
                    }
                }
            }
        ) {
            FormFieldView(
                text: $city,
                title: "",
                placeholder: "City",
                fontSize: .headline,
                fieldHeight: 60,
                floatingLabelFontSize: .footnote,
                placeholderFontSize: .headline
            )
        }
    }
}
