//
//  AddressFormView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 2026-01-30.
//

import SwiftUI

struct AddressFormView: View {
    @ObservedObject var viewModel: KycVerificationViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 25) {
            VStack(alignment: .leading, spacing: 25) {
                KycFilePickerRow(
                    title: "Attach Address Proof:",
                    fileName: viewModel.addressFileName
                ) {
                    viewModel.presentFileSourcePicker(for: .address)
                }
                
                Text("* The document must be no older than 3 months and clearly show your name and address")
                    .customFont(font: .robotoRegular, size: .footnote)
                    .foregroundColor(.secondaryText)
                    .multilineTextAlignment(.leading)
                    .padding(.horizontal, 30)

                PrimaryActionButton(title: "Verify Address", verticalPaddingsForText: 2) {
                    Task { await viewModel.submitAddress() }
                }
                    .padding(.top, 4)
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

private struct AddressFormViewPreview: View {
    @StateObject private var viewModel = KycVerificationViewModel(api: MockApiManager(), selectedTab: .address)

    var body: some View {
        AddressFormView(viewModel: viewModel)
            .padding()
            .background(Color.primaryBackground)
    }
}

#Preview {
    AddressFormViewPreview()
}
