//
//  IdentityVerificationSection.swift
//  UEXiOS
//
//  Created by Maks Paidych on 2026-01-30.
//

import SwiftUI

struct IdentityVerificationSection: View {
    @ObservedObject var viewModel: KycVerificationViewModel

    var body: some View {
        switch viewModel.identityState {
        case .form:
            IdentityFormView(viewModel: viewModel)
        case .pending:
            IdentityStatusView(
                status: .pending,
                identityType: viewModel.identityType,
                identityNumber: viewModel.identityNumber,
                fileName: viewModel.identityFileName
            )
        case .verified:
            IdentityStatusView(
                status: .verified,
                identityType: viewModel.identityType,
                identityNumber: viewModel.identityNumber,
                fileName: viewModel.identityFileName
            )
        case .rejected:
            IdentityStatusView(
                status: .rejected,
                identityType: viewModel.identityType,
                identityNumber: viewModel.identityNumber,
                fileName: viewModel.identityFileName,
                rejectedReasons: viewModel.rejectedReasons
            )
        }
    }
}

private struct IdentityVerificationSectionPreview: View {
    @StateObject private var viewModel = KycVerificationViewModel(api: MockApiManager())

    var body: some View {
        IdentityVerificationSection(viewModel: viewModel)
            .padding()
            .background(Color.primaryBackground)
    }
}

#Preview {
    IdentityVerificationSectionPreview()
}
