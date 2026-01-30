//
//  ChangeEmailView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 2026-01-30.
//

import SwiftUI

struct ChangeEmailView: View {
    @EnvironmentObject private var router: Router
    @StateObject private var viewModel: ChangeEmailViewModel

    init(viewModel: ChangeEmailViewModel = ChangeEmailViewModel()) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    var body: some View {
        AccountEditContainer(
            title: "Change Email",
            subtitle: "Update your email for up to date access",
            onBack: { router.pop() },
            onCancel: { router.pop() },
            onSave: {
                router.pop()
            }
        ) {
            VStack(spacing: 30) {
                CustomTextField(
                   text: $viewModel.oldEmail,
                   placeholder: "Old email",
                   isMandatory: false
                )
                
                CustomTextField(
                   text: $viewModel.newEmail,
                   placeholder: "New email",
                   isMandatory: false
                )

            }
        }
    }
}

#Preview {
    ChangeEmailView()
}
