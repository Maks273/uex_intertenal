//
//  AccountComponents.swift
//  UEXiOS
//
//  Created by Maks Paidych on 2026-01-30.
//

import SwiftUI
import _PhotosUI_SwiftUI

struct AccountHeaderCardView: View {
    @ObservedObject var viewModel: AccountFlowViewModel
    let name: String
    let accountId: String
    let onTap: () -> Void
    var onCopyAddress: (() -> Void)? = nil

    @State private var showImagePicker = false
    @State private var pickerSource: UIImagePickerController.SourceType = .photoLibrary
    @State private var selectedUIImage: UIImage? = nil

    private var profileImageUrl: String? {
        viewModel.profilePictureUrl
    }

    var body: some View {
        VStack {
            Button(action: onTap) {
                HStack(spacing: 12) {
                    let avatarBackgroundSize: CGFloat = 71
                    let avatarSize: CGFloat = 68
                    ZStack {
                        Circle()
                            .stroke(Color.primaryGreen.opacity(0.6), lineWidth: 2)
                            .frame(width: avatarBackgroundSize, height: avatarBackgroundSize)
                        
                        Button {
                            showImageSourceActionSheet()
                        } label: {
                            if let image = selectedUIImage {
                                Image(uiImage: image)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: avatarSize, height: avatarSize)
                                    .clipShape(Circle())
                            } else if let profileImageUrl,
                                      let url = URL(string: profileImageUrl) {
                                //print("AccountHeaderCardView: Loading profile image from URL: \(url.absoluteString)")
                                RemoteImageView(imageUrl: url, useWebSVG: true)
                                    .frame(width: avatarSize, height: avatarSize)
                                    .clipShape(Circle())
                            } else {
                                defaultImage(size: avatarSize)
                            }
                        }
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        Text(name)
                            .customFont(font: .robotoBold, size: .headline)
                            .foregroundStyle(.primaryText)

                        HStack(spacing: 10) {
                            Text(accountId)
                                .customFont(font: .robotoRegular, size: .body)
                                .foregroundStyle(.secondaryText)

                            Button {
                                onCopyAddress?()
                            } label: {
                                Image(.copyIc)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 20, height: 20)
                                    .foregroundStyle(.primaryGrayIcons)
                            }
                        }
                    }

                    Spacer()
                    Image(.arrowForwardIc)
                        .renderingMode(.template)
                        .foregroundStyle(.primaryText)
                }
                .padding(15)
                .background(Color.white.opacity(0.08))
                .clipShape(RoundedRectangle(cornerRadius: 15))
                .overlay {
                    RoundedRectangle(cornerRadius: 15)
                        .stroke(Color.primaryGreenBorder, lineWidth: 1)
                }
            }
            .buttonStyle(.plain)
        }
        // ImagePicker Sheet
        .sheet(isPresented: $showImagePicker) {
            ImagePicker(image: $selectedUIImage, sourceType: pickerSource)
                .onDisappear {
                    guard let image = selectedUIImage else { return }
                    Task {
                        await uploadSelectedImage(image)
                    }
                }
        }
    }

    @ViewBuilder
    private func defaultImage(size: CGFloat = 71) -> some View {
        ZStack {
            Circle()
                .fill(Color.white.opacity(0.08))

            Image(.personIc)
                .resizable()
                .scaledToFit()
                .frame(width: size * 0.5, height: size * 0.5)
                .foregroundStyle(.primaryText)
        }
        .frame(width: size, height: size)
        .clipShape(Circle())
    }

    private func showImageSourceActionSheet() {
        #if os(iOS)
        let alert = UIAlertController(title: "Select Photo", message: nil, preferredStyle: .actionSheet)
        alert.addAction(UIAlertAction(title: "Camera", style: .default) { _ in
            pickerSource = .camera
            showImagePicker = true
        })
        alert.addAction(UIAlertAction(title: "Photo Library", style: .default) { _ in
            pickerSource = .photoLibrary
            showImagePicker = true
        })
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        
        if let controller = UIApplication.shared.windows.first?.rootViewController {
            controller.present(alert, animated: true)
        }
        #endif
    }

    private func uploadSelectedImage(_ image: UIImage) async {
        guard let data = image.resized(to: 1024)?.jpegData(compressionQuality: 0.8) else { return }
        await viewModel.uploadProfileImage(data: data)
    }
}

// MARK: - UIImage Resize Extension
extension UIImage {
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



