//
//  AddressStatusView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 2026-01-30.
//

import SwiftUI

struct AddressStatusView: View {
    let status: KycStatus
    let fileName: String
    let rejectedReasons: [String]

    init(status: KycStatus, fileName: String, rejectedReasons: [String] = []) {
        self.status = status
        self.fileName = fileName
        self.rejectedReasons = rejectedReasons
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            KycStatusCard(status: status)

            KycDocumentFileRow(
                title: "Photo Address:",
                fileName: fileName,
                usesCardBackground: true,
                verticalPadding: 25,
                horizontalPadding: 35
            )

            if status == .rejected {
                PrimaryActionButton(title: "Update data") {}
            KycRequirementsView(title: "User identity update rejected:", items: rejectedReasons)
            }
        }
    }
}

#Preview("Address Status Pending") {
    AddressStatusView(status: .pending, fileName: "IMG 1234.jpg")
        .padding()
        .background(Color.primaryBackground)
}

#Preview("Address Status Rejected") {
    AddressStatusView(
        status: .rejected,
        fileName: "IMG 1234.jpg",
        rejectedReasons: [
            "The submitted data is incomplete or contains errors",
            "The uploaded files are in the wrong format or are corrupted"
        ]
    )
    .padding()
    .background(Color.primaryBackground)
}
