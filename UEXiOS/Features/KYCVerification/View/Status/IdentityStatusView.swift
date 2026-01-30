//
//  IdentityStatusView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 2026-01-30.
//

import SwiftUI

struct IdentityStatusView: View {
    let status: KycStatus
    let identityType: String
    let identityNumber: String
    let fileName: String
    let rejectedReasons: [String]

    init(
        status: KycStatus,
        identityType: String,
        identityNumber: String,
        fileName: String,
        rejectedReasons: [String] = []
    ) {
        self.status = status
        self.identityType = identityType
        self.identityNumber = identityNumber
        self.fileName = fileName
        self.rejectedReasons = rejectedReasons
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            KycStatusCard(status: status)

            KycDetailsCard(rows: [
                ("Identity Type", identityType),
                ("Identity Number", identityNumber)
            ]) {
                KycDocumentFileRow(title: "Photo the document:", fileName: fileName)
                    .padding(.top, status == .rejected ? 5 : 20)
            }

            if status == .rejected {
                PrimaryActionButton(title: "Update data") {}
            KycRequirementsView(title: "User identity update rejected:", items: rejectedReasons)
            }
        }
    }
}

#Preview("Identity Status Pending") {
    IdentityStatusView(
        status: .pending,
        identityType: "National ID",
        identityNumber: "12345678",
        fileName: "IMG 1234.jpg"
    )
    .padding()
    .background(Color.primaryBackground)
}

#Preview("Identity Status Rejected") {
    IdentityStatusView(
        status: .rejected,
        identityType: "National ID",
        identityNumber: "12345678",
        fileName: "IMG 1234.jpg",
        rejectedReasons: [
            "The submitted data is incomplete or contains errors",
            "The document is invalid, expired, or unreadable"
        ]
    )
    .padding()
    .background(Color.primaryBackground)
}
