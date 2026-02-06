//
//  IdentityFormView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 2026-01-30.
//

import SwiftUI

struct IdentityFormView: View {
    @ObservedObject var viewModel: KycVerificationViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            VStack(alignment: .leading, spacing: 25) {
                SelectionFieldView(
                    title: "Identity Type:",
                    value: viewModel.identityType,
                    placeholder: "Select",
                    variant: .large
                ) {
                    viewModel.presentIdentityTypePicker()
                }

                FormFieldView(
                    text: $viewModel.identityNumber,
                    title: "",
                    placeholder: "Identity Number",
                    fieldHeight: 60
                )
                .padding(.top, 15)

                KycFilePickerRow(
                    title: "Add a photo to the document:",
                    fileName: viewModel.identityFileName
                ) {
                    viewModel.presentFileSourcePicker(for: .identity)
                }

                PrimaryActionButton(title: "Verify Identity") {
                    Task { await viewModel.submitIdentity() }
                }
                    .padding(.top, 15)
            }
            .padding(16)
            .background(Image(.background3Ic))
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .overlay {
                RoundedRectangle(cornerRadius: 20)
                    .stroke(Color.primaryGreenBorder, lineWidth: 1)
            }

            KycRequirementsView(title: "Photo requirements:", items: [
            "Clarity — The photo should be clear, without blur or glare",
            "Full visibility — The document must be fully visible and not cropped",
            "Lighting — The photo should be well lit, without reflections",
            "Format — The photo should be in .jpg, .jpeg or .png format"
            ])
        }
    }
}

private struct IdentityFormViewPreview: View {
    @StateObject private var viewModel = KycVerificationViewModel(api: MockApiManager())

    var body: some View {
        IdentityFormView(viewModel: viewModel)
            .padding()
            .background(Color.primaryBackground)
    }
}

#Preview {
    IdentityFormViewPreview()
}
