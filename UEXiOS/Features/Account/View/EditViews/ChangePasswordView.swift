//
//  ChangePasswordView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 2026-01-30.
//

import SwiftUI

struct ChangePasswordView: View {
    @EnvironmentObject private var router: Router
    @StateObject private var viewModel: ChangePasswordViewModel
    
    init(viewModel: ChangePasswordViewModel = ChangePasswordViewModel()) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }
    
    var body: some View {
        AccountEditContainer(
            title: "Change Password",
            subtitle: "Change your password for stronger security",
            onBack: { router.pop() },
            onCancel: { router.pop() },
            onSave: {
                Task {
                    let ok = await viewModel.submit()
                    if ok {
                        router.pop()
                    }
                }
            }
        ) {
            VStack(spacing: 30) {
                CustomTextField(
                    text: $viewModel.oldPassword,
                    placeholder: "Old password",
                    isMandatory: false
                )
                CustomTextField(
                    text: $viewModel.newPassword,
                    placeholder: "New password",
                    isMandatory: false
                )
                CustomTextField(
                    text: $viewModel.confirmPassword,
                    placeholder: "Confirm password",
                    isMandatory: false
                )
            }
        }
    }
}

#Preview {
    ChangePasswordView()
}
