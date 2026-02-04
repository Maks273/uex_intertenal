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
        _country = State(initialValue: viewModel.user.profile?.country?.name ?? "")
    }

    var body: some View {
        AccountEditContainer(
            title: "Change Country",
            subtitle: "Used to comply with regional regulations",
            onBack: { router.pop() },
            onCancel: { router.pop() },
            onSave: {
                // NOTE: API expects `country_id`. Country selection is not implemented on this screen yet,
                // so we don't mutate local state here to avoid persisting an invalid/unsynced country.
                Task {
                    let ok = await viewModel.savePersonalInformation()
                    if ok {
                        router.pop()
                    }
                }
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
