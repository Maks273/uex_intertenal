//
//  AddressVerificationSection.swift
//  UEXiOS
//
//  Created by Maks Paidych on 2026-01-30.
//

import SwiftUI

struct AddressVerificationSection: View {
    @ObservedObject var viewModel: KycVerificationViewModel

    var body: some View {
        switch viewModel.addressState {
        case .form:
            AddressFormView(viewModel: viewModel)
        case .pending:
            AddressStatusView(
                status: .pending,
                fileName: viewModel.addressFileName
            )
        case .verified:
            AddressStatusView(
                status: .verified,
                fileName: viewModel.addressFileName
            )
        case .rejected:
            AddressStatusView(
                status: .rejected,
                fileName: viewModel.addressFileName,
                rejectedReasons: viewModel.rejectedReasons
            )
        }
    }
}

private struct AddressVerificationSectionPreview: View {
    @StateObject private var viewModel = KycVerificationViewModel(api: MockApiManager(), selectedTab: .address)

    var body: some View {
        AddressVerificationSection(viewModel: viewModel)
            .padding()
            .background(Color.primaryBackground)
    }
}

#Preview {
    AddressVerificationSectionPreview()
}
