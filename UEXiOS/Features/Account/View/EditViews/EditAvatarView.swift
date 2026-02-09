//
//  EditAvatarView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 2026-02-04.
//

import SwiftUI
import UIKit
import Photos
import AVFoundation

struct EditAvatarView: View {
    @EnvironmentObject private var router: Router
    @ObservedObject var viewModel: AccountFlowViewModel

    @State private var activeActionSheet: DashboardActionSheetItem?
    @State private var pendingPickerRoute: DashboardActionRoute?
    @State private var showImagePicker = false
    @State private var pickerSource: UIImagePickerController.SourceType = .photoLibrary
    @State private var selectedUIImage: UIImage?
    @State private var selectedImageURL: URL?
    @State private var showRemoveConfirm = false

    private var avatarURL: URL? {
        guard let urlString = viewModel.profilePictureUrl else { return nil }
        return URL(string: urlString)
    }

    private var hasAvatar: Bool {
        avatarURL != nil
    }

    var body: some View {
        ZStack(alignment: .top) {
            Image(.background2Ic)
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()

            VStack(alignment: .leading, spacing: 20) {
                Button(action: { router.pop() }) {
                    Image(.backSmallIc)
                        .renderingMode(.template)
                        .foregroundStyle(.primaryGrayIcons)
                        .padding(.vertical, 16.5)
                        .padding(.horizontal, 19.5)
                        .background(Color.white.opacity(0.1))
                        .clipShape(Circle())
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("EDIT AVATAR")
                        .customFont(font: .robotoBold, size: .titleXL)
                        .foregroundStyle(.primaryText)
                        .kerning(1.1)

                    Text("Visible to other users • Max size 5 MB")
                        .customFont(font: .robotoRegular, size: .body)
                        .foregroundStyle(.primaryText)
                }

                

                HStack {
                    Spacer()
                    AccountAvatarCircleView(imageUrl: avatarURL, size: 200, borderWidth: 3)
                    Spacer()
                }

                

                if !hasAvatar {
                    PrimaryActionButton(title: "Add avatar") {
                        withAnimation(.easeInOut) {
                            activeActionSheet = .photoSource
                        }
                    }
                    .frame(height: 50)
                    .padding(.top, 10)
                }

                if hasAvatar {
                    HStack(spacing: 12) {
                        /*
                        SecondaryActionButton(title: "Delete", showsBorder: false) {
                            showRemoveConfirm = true
                        }
                        .frame(height: 44)
                         */

                        PrimaryActionButton(title: "Change photo") {
                            withAnimation(.easeInOut) {
                                activeActionSheet = .photoSource
                            }
                        }
                        .frame(height: 44)
                    }
                    .padding(.top, 10)
                }

                Spacer(minLength: 24)
            }
            .padding(.horizontal, 24)
            .padding(.top, 16)
        }
        .navigationBarHidden(true)
        .sheet(isPresented: $showImagePicker) {
            ImagePicker(image: $selectedUIImage, imageURL: $selectedImageURL, sourceType: pickerSource)
                .onDisappear {
                    guard let image = selectedUIImage else { return }
                    Task {
                        await uploadSelectedImage(image, originalURL: selectedImageURL)
                        await MainActor.run {
                            selectedUIImage = nil
                            selectedImageURL = nil
                        }
                    }
                }
        }
        .onChange(of: activeActionSheet) { _, newValue in
            // Present image picker only after the bottom sheet is fully dismissed.
            guard newValue == nil, let route = pendingPickerRoute else { return }
            pendingPickerRoute = nil
            Task { @MainActor in
                await handlePickerRoute(route)
            }
        }
        .overlay {
            DepositWithdrawSheetOverlay(activeActionSheet: $activeActionSheet) { route in
                // Avoid presenting a new sheet while this one is animating out.
                pendingPickerRoute = route
            }

            if showRemoveConfirm {
                ConfirmationBottomSheet(
                    title: "Remove avatar?",
                    message: "This will reset your avatar to default.",
                    primaryTitle: "Remove",
                    secondaryTitle: "Cancel",
                    isPrimaryDisabled: false,
                    onPrimary: {
                        viewModel.user.picture = nil
                        viewModel.user.pictureThumb = nil
                        showRemoveConfirm = false
                    },
                    onSecondary: {
                        showRemoveConfirm = false
                    },
                    onTapOutside: {
                        showRemoveConfirm = false
                    }
                )
            }
        }
        .toastable()
    }

    @MainActor
    private func handlePickerRoute(_ route: DashboardActionRoute) async {
        switch route {
        case .photoLibrary:
            guard await ensurePhotoLibraryAccess() else { return }
            pickerSource = .photoLibrary
            showImagePicker = true
        case .camera:
            guard UIImagePickerController.isSourceTypeAvailable(.camera) else {
                ToastManager.shared.show(type: .error, message: "Camera is not available on this device.")
                return
            }
            guard await ensureCameraAccess() else { return }
            pickerSource = .camera
            showImagePicker = true
        default:
            break
        }
    }

    @MainActor
    private func ensurePhotoLibraryAccess() async -> Bool {
        let status = PHPhotoLibrary.authorizationStatus(for: .readWrite)
        switch status {
        case .authorized, .limited:
            return true
        case .notDetermined:
            let newStatus = await PHPhotoLibrary.requestAuthorization(for: .readWrite)
            return newStatus == .authorized || newStatus == .limited
        case .denied, .restricted:
            ToastManager.shared.show(type: .error, message: "Please allow Photo Library access in Settings.")
            return false
        @unknown default:
            ToastManager.shared.show(type: .error, message: "Unable to access Photo Library.")
            return false
        }
    }

    @MainActor
    private func ensureCameraAccess() async -> Bool {
        let status = AVCaptureDevice.authorizationStatus(for: .video)
        switch status {
        case .authorized:
            return true
        case .notDetermined:
            let granted = await withCheckedContinuation { cont in
                AVCaptureDevice.requestAccess(for: .video) { cont.resume(returning: $0) }
            }
            return granted
        case .denied, .restricted:
            ToastManager.shared.show(type: .error, message: "Please allow Camera access in Settings.")
            return false
        @unknown default:
            ToastManager.shared.show(type: .error, message: "Unable to access Camera.")
            return false
        }
    }

    private func uploadSelectedImage(_ image: UIImage, originalURL: URL?) async {
        guard let data = image.resized(to: 1024)?.jpegData(compressionQuality: 0.8) else { return }
        do {
            let baseName = originalURL?.deletingPathExtension().lastPathComponent.trimmingCharacters(in: .whitespacesAndNewlines)
            let safeBase = (baseName?.isEmpty == false) ? baseName! : "photo-\(Int(Date().timeIntervalSince1970))"
            let fileName = safeBase + ".jpg"
            let message = try await viewModel.uploadProfileImage(data: data, fileName: fileName)
            await MainActor.run {
                // Back to `AccountView` (AccountView -> AccountInformationView -> EditAvatarView)
                router.pop(count: 2)
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                    ToastManager.shared.show(type: .success, message: message)
                }
            }
        } catch {
            await MainActor.run {
                let apiMessage = (error as? APIError)?.errorMessage
                ToastManager.shared.show(type: .error, message: apiMessage ?? error.localizedDescription)
            }
        }
    }
}



// MARK: - UIImage Resize
private extension UIImage {
    func resized(to maxDimension: CGFloat) -> UIImage? {
        let aspectRatio = size.width / size.height
        var newSize: CGSize
        if size.width > size.height {
            newSize = CGSize(width: maxDimension, height: maxDimension / aspectRatio)
        } else {
            newSize = CGSize(width: maxDimension * aspectRatio, height: maxDimension)
        }
        UIGraphicsBeginImageContextWithOptions(newSize, false, 0)
        draw(in: CGRect(origin: .zero, size: newSize))
        let newImage = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        return newImage
    }
}

