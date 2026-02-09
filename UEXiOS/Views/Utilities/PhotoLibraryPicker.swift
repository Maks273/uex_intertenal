//
//  PhotoLibraryPicker.swift
//  UEXiOS
//
//  Created by Maks Paidych on 2026-02-06.
//

import SwiftUI
import PhotosUI
import UniformTypeIdentifiers

struct PhotoLibraryPicker: UIViewControllerRepresentable {
    let onPick: (KycUploadFile) -> Void
    let onCancel: () -> Void

    func makeUIViewController(context: Context) -> PHPickerViewController {
        var config = PHPickerConfiguration(photoLibrary: .shared())
        config.filter = .images
        config.selectionLimit = 1

        let picker = PHPickerViewController(configuration: config)
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: PHPickerViewController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(onPick: onPick, onCancel: onCancel)
    }

    final class Coordinator: NSObject, PHPickerViewControllerDelegate {
        let onPick: (KycUploadFile) -> Void
        let onCancel: () -> Void

        init(onPick: @escaping (KycUploadFile) -> Void, onCancel: @escaping () -> Void) {
            self.onPick = onPick
            self.onCancel = onCancel
        }

        func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
            guard let first = results.first else {
                onCancel()
                return
            }

            let provider = first.itemProvider
            let suggestedBase = provider.suggestedName?.trimmingCharacters(in: .whitespacesAndNewlines)
            let fallbackBase = "kyc-\(Int(Date().timeIntervalSince1970))"
            let baseName = (suggestedBase?.isEmpty == false) ? suggestedBase! : fallbackBase

            func finish(data: Data, ext: String, mime: String) {
                onPick(KycUploadFile(data: data, fileName: "\(baseName).\(ext)", mimeType: mime))
            }

            if provider.hasItemConformingToTypeIdentifier(UTType.jpeg.identifier) {
                provider.loadDataRepresentation(forTypeIdentifier: UTType.jpeg.identifier) { data, _ in
                    DispatchQueue.main.async {
                        guard let data else { self.onCancel(); return }
                        finish(data: data, ext: "jpg", mime: "image/jpeg")
                    }
                }
                return
            }

            if provider.hasItemConformingToTypeIdentifier(UTType.png.identifier) {
                provider.loadDataRepresentation(forTypeIdentifier: UTType.png.identifier) { data, _ in
                    DispatchQueue.main.async {
                        guard let data else { self.onCancel(); return }
                        finish(data: data, ext: "png", mime: "image/png")
                    }
                }
                return
            }

            if provider.canLoadObject(ofClass: UIImage.self) {
                provider.loadObject(ofClass: UIImage.self) { object, _ in
                    guard let image = object as? UIImage,
                          let data = image.jpegData(compressionQuality: 0.9) else {
                        DispatchQueue.main.async { self.onCancel() }
                        return
                    }
                    DispatchQueue.main.async { finish(data: data, ext: "jpg", mime: "image/jpeg") }
                }
                return
            }

            onCancel()
        }
    }
}

