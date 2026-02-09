//
//  CameraPickerSheet.swift
//  UEXiOS
//
//  Created by Maks Paidych on 2026-02-06.
//

import SwiftUI

struct CameraPickerSheet: View {
    let onPick: (KycUploadFile) -> Void
    let onCancel: () -> Void

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        KycCameraCaptureView(
            onCapture: { data in
                let fileName = "kyc-\(Int(Date().timeIntervalSince1970)).jpg"
                onPick(KycUploadFile(data: data, fileName: fileName, mimeType: "image/jpeg"))
                dismiss()
            },
            onCancel: {
                onCancel()
                dismiss()
            }
        )
    }
}

