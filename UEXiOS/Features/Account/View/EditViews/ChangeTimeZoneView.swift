//
//  ChangeTimeZoneView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 30.01.2026.
//

import SwiftUI


struct ChangeTimeZoneView: View {
    @EnvironmentObject private var router: Router
    @ObservedObject var viewModel: AccountFlowViewModel
    @State private var timeZone: String

    init(viewModel: AccountFlowViewModel) {
        self.viewModel = viewModel
        _timeZone = State(initialValue: viewModel.information.timeZone)
    }

    var body: some View {
        AccountEditContainer(
            title: "Time zone",
            subtitle: "Select your local time zone",
            onBack: { router.pop() },
            onCancel: { router.pop() },
            onSave: {
                viewModel.updateTimeZone(timeZone)
                router.pop()
            }
        ) {
            SelectionFieldView(
                title: "",
                value: timeZone,
                placeholder: "Time Zone",
                fieldHeight: 60
            ) {
                // Hook up selection list later
            }
        }
    }
}



#Preview("Change Time Zone") {
    ChangeTimeZoneView(viewModel: .mockNewUser())
        .environmentObject(Router())
}
