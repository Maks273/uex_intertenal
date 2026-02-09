//
//  KycVerificationView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 2026-01-30.
//

import SwiftUI
import UniformTypeIdentifiers

struct KycVerificationView: View {
    @EnvironmentObject private var router: Router
    @StateObject private var viewModel: KycVerificationViewModel

    init(viewModel: KycVerificationViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    var body: some View {
        ZStack(alignment: .top) {
            Image(.background2Ic)
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()

            VStack(spacing: 16) {
                UexNavigationView(title: "") {
                    router.pop()
                }

                PaddedScrollView(verticalPadding: 0, horizontalPadding: 20) {
                    VStack(alignment: .leading, spacing: 16) {
                        Text("KYC VERIFICATIONS")
                            .customFont(font: .robotoBold, size: .titleXL)
                            .foregroundStyle(.primaryText)
                            .kerning(1.2)

                        Text("Verification is required to confirm your identity, ensure account security, and gain access to all features of the service")
                            .customFont(font: .robotoRegular, size: .body)
                            .foregroundStyle(.primaryText)

                        CustomHorizontalSelector(
                            options: KycTab.allCases,
                            selectedOption: viewModel.selectedTab,
                            baseLineHorizontalInset: -25,
                            title: { $0.title }
                        ) { option in
                            viewModel.selectedTab = option
                        }
                        // Ensure tabs stay tappable even if any content below overlaps.
                        .contentShape(Rectangle())
                        .zIndex(100)

                        Group {
                            switch viewModel.selectedTab {
                            case .identity:
                                IdentityVerificationSection(viewModel: viewModel)
                            case .address:
                                AddressVerificationSection(viewModel: viewModel)
                            case .tier2:
                                KycTierPlaceholderView()
                            }
                        }
                        .zIndex(0)
                        Color.clear
                            .frame(height: 24)
                    }
                    .padding(.top, 8)
                }
            }
            .padding(.top)
        }
        .navigationBarHidden(true)
        .toastable()
        .task {
            await viewModel.refreshKycStatuses()
        }
        .onChange(of: viewModel.showFileSourcePicker) { _, newValue in
            // Present the chosen source only after the full-screen picker is dismissed.
            if newValue == false {
                Task { @MainActor in
                    // Give fullScreenCover dismissal animation a moment to finish.
                    // Presenting another sheet too early can cause immediate dismiss / glitches.
                    try? await Task.sleep(nanoseconds: 150_000_000)
                    viewModel.presentPendingFileSourceIfAny()
                }
            }
        }
        .fullScreenCover(isPresented: $viewModel.showIdentityTypePicker) {
            let options: [ExchangeCurrency] = KycIdentityTypeOption.allCases.enumerated().map { index, opt in
                ExchangeCurrency(
                    id: index + 1,
                    code: opt.title,
                    name: opt.title,
                    symbol: "",
                    logo: "",
                    decimal: 0,
                    balance: nil,
                    balanceUsd: nil
                )
            }
            CurrencyPickerPopoverView(
                currencies: options,
                selectedCurrency: nil,
                onSelect: { selected in
                    let chosen = KycIdentityTypeOption.allCases.first(where: { $0.title == selected.code }) ?? .nationalId
                    viewModel.setIdentityTypeOption(chosen)
                },
                onDismiss: { viewModel.showIdentityTypePicker = false },
                title: "Select identity type",
                headerTitle: "",
                searchPlaceholder: "Search",
                showsIcon: false,
                showsHeaderTitle: false,
                showsTopBarOnAppear: true,
                showsTopBarOnDismiss: true
            )
        }
        .fullScreenCover(isPresented: $viewModel.showFileSourcePicker) {
            let sources: [KycFileSourceOption] = {
#if targetEnvironment(simulator)
                // Simulator often "supports" camera source type but fails to configure AVFoundation,
                // causing the picker to dismiss immediately. Hide camera option there.
                return KycFileSourceOption.allCases.filter { $0 != .camera }
#else
                return KycFileSourceOption.allCases
#endif
            }()
            
            let options: [ExchangeCurrency] = sources.enumerated().map { index, opt in
                ExchangeCurrency(
                    id: index + 1,
                    code: opt.title,
                    name: opt.title,
                    symbol: "",
                    logo: "",
                    decimal: 0,
                    balance: nil,
                    balanceUsd: nil
                )
            }
            CurrencyPickerPopoverView(
                currencies: options,
                selectedCurrency: nil,
                onSelect: { selected in
                    let chosen = sources.first(where: { $0.title == selected.code }) ?? .fileManager
                    viewModel.chooseFileSource(chosen)
                },
                onDismiss: { viewModel.showFileSourcePicker = false },
                title: "Select upload method",
                headerTitle: "",
                searchPlaceholder: "Search",
                showsIcon: false,
                showsHeaderTitle: false,
                showsTopBarOnAppear: true,
                showsTopBarOnDismiss: true
            )
        }
        .sheet(isPresented: $viewModel.showDocumentPicker) {
            DocumentPicker(
                allowedTypes: [UTType.pdf, UTType.jpeg, UTType.png, UTType.image],
                onPick: { url in
                    let fileName = url.lastPathComponent
                    let ext = url.pathExtension.lowercased()
                    let mimeType: String = switch ext {
                    case "pdf": "application/pdf"
                    case "png": "image/png"
                    case "jpg", "jpeg": "image/jpeg"
                    default: "application/octet-stream"
                    }
                    do {
                        let data = try Data(contentsOf: url)
                        viewModel.setPickedFile(KycUploadFile(data: data, fileName: fileName, mimeType: mimeType))
                    } catch {
                        ToastManager.shared.show(type: .error, message: error.localizedDescription)
                    }
                    viewModel.showDocumentPicker = false
                },
                onCancel: { viewModel.showDocumentPicker = false }
            )
        }
        .fullScreenCover(isPresented: $viewModel.showCameraPicker) {
            CameraPickerSheet(
                onPick: { file in
                    viewModel.setPickedFile(file)
                    viewModel.showCameraPicker = false
                },
                onCancel: { viewModel.showCameraPicker = false }
            )
        }
        .sheet(isPresented: $viewModel.showGalleryPicker) {
            PhotoLibraryPicker(
                onPick: { file in
                    viewModel.setPickedFile(file)
                    viewModel.showGalleryPicker = false
                },
                onCancel: { viewModel.showGalleryPicker = false }
            )
        }
    }
}


#Preview("KYC Identity Form") {
    KycVerificationView(viewModel: KycVerificationViewModel(api: MockApiManager()))
        .environmentObject(Router())
}

#Preview("KYC Identity Pending") {
    KycVerificationView(viewModel: .mockIdentityPending())
        .environmentObject(Router())
}

#Preview("KYC Identity Verified") {
    KycVerificationView(viewModel: .mockIdentityVerified())
        .environmentObject(Router())
}

#Preview("KYC Identity Rejected") {
    KycVerificationView(viewModel: .mockIdentityRejected())
        .environmentObject(Router())
}

#Preview("KYC Address Pending") {
    KycVerificationView(viewModel: .mockAddressPending())
        .environmentObject(Router())
}

#Preview("KYC Address Verified") {
    KycVerificationView(viewModel: .mockAddressVerified())
        .environmentObject(Router())
}

#Preview("KYC Address Rejected") {
    KycVerificationView(viewModel: .mockAddressRejected())
        .environmentObject(Router())
}
