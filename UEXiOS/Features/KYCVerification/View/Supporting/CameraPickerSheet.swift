//
//  CameraPickerSheet.swift
//  UEXiOS
//
//  Created by Cursor on 2026-02-06.
//

import SwiftUI

struct CameraPickerSheet: View {
    let onPick: (KycUploadFile) -> Void
    let onCancel: () -> Void

    @State private var image: UIImage? = nil
    @State private var imageURL: URL? = nil
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ImagePicker(image: $image, imageURL: $imageURL, sourceType: .camera)
            .onChange(of: image) { _, newValue in
                guard let newValue else { return }
                let data = newValue.jpegData(compressionQuality: 0.9) ?? Data()
                let fileNameFromUrl = imageURL?.lastPathComponent.trimmingCharacters(in: .whitespacesAndNewlines)
                let fileName = (fileNameFromUrl?.isEmpty == false)
                    ? fileNameFromUrl!
                    : "kyc-\(Int(Date().timeIntervalSince1970)).jpg"
                onPick(KycUploadFile(data: data, fileName: fileName, mimeType: "image/jpeg"))
                dismiss()
            }
            .onDisappear {
                if image == nil {
                    onCancel()
                }
            }
    }
}

