//
//  KycCameraCaptureView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 2026-02-09.
//

import SwiftUI
import AVFoundation
import Combine
/// A lightweight custom camera for KYC photo capture.
/// We avoid `UIImagePickerController` here because on some devices/iOS versions
/// it may immediately dismiss with logs like "Failed to find a valid fallback video configuration."
struct KycCameraCaptureView: View {
    let onCapture: (Data) -> Void
    let onCancel: () -> Void

    @StateObject private var viewModel = KycCameraViewModel()

    var body: some View {
        ZStack(alignment: .bottom) {
            CameraPreview(session: viewModel.session)
                .ignoresSafeArea()

            VStack(spacing: 12) {
                if let error = viewModel.errorMessage, !error.isEmpty {
                    Text(error)
                        .customFont(font: .robotoRegular, size: .footnote)
                        .foregroundStyle(.primaryText)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                        .background(Color.black.opacity(0.35))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .padding(.horizontal, 16)
                }

                HStack {
                    Button {
                        onCancel()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(.primaryText)
                            .frame(width: 44, height: 44)
                            .background(Color.black.opacity(0.35))
                            .clipShape(Circle())
                    }
                    .buttonStyle(.plain)

                    Spacer()

                    Button {
                        viewModel.capturePhoto { data in
                            onCapture(data)
                        }
                    } label: {
                        ZStack {
                            Circle()
                                .stroke(Color.white.opacity(0.9), lineWidth: 3)
                                .frame(width: 72, height: 72)
                            Circle()
                                .fill(Color.white.opacity(viewModel.isCapturing ? 0.35 : 0.9))
                                .frame(width: 58, height: 58)
                        }
                    }
                    .buttonStyle(.plain)
                    .disabled(!viewModel.isReady || viewModel.isCapturing)

                    Spacer()

                    // Right spacer to balance the close button.
                    Color.clear
                        .frame(width: 44, height: 44)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 28)
            }
        }
        .task {
            await viewModel.prepareAndStart()
        }
        .onDisappear {
            viewModel.stop()
        }
    }
}

// MARK: - View model (MainActor) + session controller (nonisolated)

/// Main-actor SwiftUI-friendly state holder.
@MainActor
final class KycCameraViewModel: ObservableObject {
    @Published private(set) var isReady: Bool = false
    @Published private(set) var isCapturing: Bool = false
    @Published var errorMessage: String?

    fileprivate let controller = KycCameraSessionController()

    var session: AVCaptureSession { controller.session }

    init() {
        controller.onReadyChanged = { [weak self] ready in
            DispatchQueue.main.async { self?.isReady = ready }
        }
        controller.onCapturingChanged = { [weak self] capturing in
            DispatchQueue.main.async { self?.isCapturing = capturing }
        }
        controller.onError = { [weak self] message in
            DispatchQueue.main.async { self?.errorMessage = message }
        }
    }

    func prepareAndStart() async {
        await controller.prepareAndStart()
    }

    func stop() {
        controller.stop()
    }

    func capturePhoto(_ onData: @escaping (Data) -> Void) {
        controller.capturePhoto(onData: onData)
    }
}

/// Non-actor camera session controller used from a private session queue.
final class KycCameraSessionController: NSObject, AVCapturePhotoCaptureDelegate {
    let session = AVCaptureSession()

    var onReadyChanged: ((Bool) -> Void)?
    var onCapturingChanged: ((Bool) -> Void)?
    var onError: ((String) -> Void)?

    private let sessionQueue = DispatchQueue(label: "uex.kyc.camera.session")
    private let photoOutput = AVCapturePhotoOutput()
    private var pendingCaptureHandler: ((Data) -> Void)?
    private var isConfigured: Bool = false

    func prepareAndStart() async {
        let status = AVCaptureDevice.authorizationStatus(for: .video)
        switch status {
        case .authorized:
            break
        case .notDetermined:
            let granted = await withCheckedContinuation { cont in
                AVCaptureDevice.requestAccess(for: .video) { cont.resume(returning: $0) }
            }
            guard granted else {
                onError?("Please allow Camera access in Settings.")
                return
            }
        case .denied, .restricted:
            onError?("Please allow Camera access in Settings.")
            return
        @unknown default:
            onError?("Unable to access Camera.")
            return
        }

        await withCheckedContinuation { cont in
            sessionQueue.async { [weak self] in
                guard let self else { cont.resume(); return }
                do {
                    if !self.isConfigured {
                        try self.configure()
                        self.isConfigured = true
                    }
                    self.session.startRunning()
                    self.onReadyChanged?(self.session.isRunning)
                } catch {
                    self.onError?(error.localizedDescription)
                    self.onReadyChanged?(false)
                }
                cont.resume()
            }
        }
    }

    func stop() {
        sessionQueue.async { [weak self] in
            guard let self else { return }
            if self.session.isRunning {
                self.session.stopRunning()
            }
        }
    }

    func capturePhoto(onData: @escaping (Data) -> Void) {
        pendingCaptureHandler = onData
        // Delegate callbacks for `AVCapturePhotoCaptureDelegate` are main-actor isolated in modern SDKs,
        // so we also start capture from the main actor.
        Task { @MainActor in
            self.onCapturingChanged?(true)
        }

        sessionQueue.async { [weak self] in
            guard let self else { return }
            let settings: AVCapturePhotoSettings
            if self.photoOutput.availablePhotoCodecTypes.contains(.jpeg) {
                settings = AVCapturePhotoSettings(format: [AVVideoCodecKey: AVVideoCodecType.jpeg])
            } else {
                settings = AVCapturePhotoSettings()
            }
            // Avoid NSException:
            // settings.photoQualityPrioritization must not be higher than photoOutput.maxPhotoQualityPrioritization
            settings.photoQualityPrioritization = self.clampedQualityPrioritization(
                desired: .quality,
                max: self.photoOutput.maxPhotoQualityPrioritization
            )
            Task { @MainActor in
                self.photoOutput.capturePhoto(with: settings, delegate: self)
            }
        }
    }

    private func clampedQualityPrioritization(
        desired: AVCapturePhotoOutput.QualityPrioritization,
        max: AVCapturePhotoOutput.QualityPrioritization
    ) -> AVCapturePhotoOutput.QualityPrioritization {
        switch max {
        case .speed:
            return .speed
        case .balanced:
            // If `.quality` isn't supported, fall back to `.balanced`.
            return desired == .speed ? .speed : .balanced
        case .quality:
            return desired
        @unknown default:
            return .balanced
        }
    }

    private func configure() throws {
        session.beginConfiguration()
        defer { session.commitConfiguration() }
        session.sessionPreset = .photo

        let device =
            AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back)
            ?? AVCaptureDevice.default(for: .video)

        guard let camera = device else {
            throw NSError(domain: "KycCamera", code: 1, userInfo: [NSLocalizedDescriptionKey: "Camera is not available on this device."])
        }

        let input = try AVCaptureDeviceInput(device: camera)
        guard session.canAddInput(input) else {
            throw NSError(domain: "KycCamera", code: 2, userInfo: [NSLocalizedDescriptionKey: "Unable to configure camera input."])
        }
        session.addInput(input)

        guard session.canAddOutput(photoOutput) else {
            throw NSError(domain: "KycCamera", code: 3, userInfo: [NSLocalizedDescriptionKey: "Unable to configure camera output."])
        }
        session.addOutput(photoOutput)
    }

    // MARK: AVCapturePhotoCaptureDelegate
    func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
        onCapturingChanged?(false)
        if let error {
            onError?(error.localizedDescription)
            pendingCaptureHandler = nil
            return
        }
        guard let data = photo.fileDataRepresentation() else {
            onError?("Failed to capture photo.")
            pendingCaptureHandler = nil
            return
        }
        pendingCaptureHandler?(data)
        pendingCaptureHandler = nil
    }
}

// MARK: - Preview Layer wrapper

private struct CameraPreview: UIViewRepresentable {
    let session: AVCaptureSession

    func makeUIView(context: Context) -> PreviewView {
        let v = PreviewView()
        v.videoPreviewLayer?.session = session
        v.videoPreviewLayer?.videoGravity = .resizeAspectFill
        return v
    }

    func updateUIView(_ uiView: PreviewView, context: Context) {
        uiView.videoPreviewLayer?.session = session
    }

    final class PreviewView: UIView {
        override class var layerClass: AnyClass { AVCaptureVideoPreviewLayer.self }
        var videoPreviewLayer: AVCaptureVideoPreviewLayer? { layer as? AVCaptureVideoPreviewLayer }
    }
}

