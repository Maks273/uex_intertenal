//
//  ChangeCountryView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 30.01.2026.
//

import SwiftUI

struct ChangeCountryView: View {
    @EnvironmentObject private var router: Router
    @ObservedObject var viewModel: AccountFlowViewModel
    @State private var country: String

    init(viewModel: AccountFlowViewModel) {
        self.viewModel = viewModel
        _country = State(initialValue: viewModel.information.country)
    }

    var body: some View {
        AccountEditContainer(
            title: "Change Country",
            subtitle: "Used to comply with regional regulations",
            onBack: { router.pop() },
            onCancel: { router.pop() },
            onSave: {
                viewModel.updateCountry(country)
                router.pop()
            }
        ) {
            SelectionFieldView(
                title: "",
                value: country,
                placeholder: "Country",
                fieldHeight: 60
            ) {
                // Hook up selection list later
            }
        }
    }
}

#Preview("Change Country") {
    ChangeCountryView(viewModel: .mockNewUser())
        .environmentObject(Router())
}
