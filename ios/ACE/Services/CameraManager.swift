import SwiftUI
import AVFoundation
import PhotosUI

// ============================================================
// Camera & Photo Manager — ACE Tennis App
// Camera capture + photo library access
// ============================================================

@MainActor
final class CameraManager: ObservableObject {
    @Published var isCameraAuthorized = false
    @Published var isPhotoLibraryAuthorized = false
    @Published var capturedImage: UIImage?

    // MARK: - Camera Authorization

    func requestCameraAccess() async {
        let status = AVCaptureDevice.authorizationStatus(for: .video)

        switch status {
        case .authorized:
            isCameraAuthorized = true
        case .notDetermined:
            let granted = await AVCaptureDevice.requestAccess(for: .video)
            isCameraAuthorized = granted
        default:
            isCameraAuthorized = false
        }
    }

    // MARK: - Photo Library Authorization

    func requestPhotoLibraryAccess() async {
        let status = PHPhotoLibrary.authorizationStatus(for: .readWrite)

        switch status {
        case .authorized, .limited:
            isPhotoLibraryAuthorized = true
        case .notDetermined:
            let newStatus = await PHPhotoLibrary.requestAuthorization(for: .readWrite)
            isPhotoLibraryAuthorized = newStatus == .authorized || newStatus == .limited
        default:
            isPhotoLibraryAuthorized = false
        }
    }

    // MARK: - Save to Photo Library

    func saveImageToLibrary(_ image: UIImage) async -> Bool {
        guard isPhotoLibraryAuthorized else {
            await requestPhotoLibraryAccess()
            guard isPhotoLibraryAuthorized else { return false }
            return await saveImageToLibrary(image)
        }

        return await withCheckedContinuation { continuation in
            PHPhotoLibrary.shared().performChanges({
                PHAssetChangeRequest.creationRequestForAsset(from: image)
            }) { success, error in
                if let error {
                    print("[ACE] Failed to save photo: \(error)")
                }
                continuation.resume(returning: success)
            }
        }
    }
}

// MARK: - Camera Preview (UIViewRepresentable)

struct CameraPreview: UIViewRepresentable {
    let session: AVCaptureSession

    func makeUIView(context: Context) -> UIView {
        let view = UIView(frame: .zero)
        let previewLayer = AVCaptureVideoPreviewLayer(session: session)
        previewLayer.videoGravity = .resizeAspectFill
        view.layer.addSublayer(previewLayer)

        DispatchQueue.main.async {
            previewLayer.frame = view.bounds
        }

        return view
    }

    func updateUIView(_ uiView: UIView, context: Context) {
        if let layer = uiView.layer.sublayers?.first as? AVCaptureVideoPreviewLayer {
            layer.frame = uiView.bounds
        }
    }
}

// MARK: - Camera Capture View

struct CameraCaptureView: View {
    @StateObject private var cameraManager = CameraManager()
    @State private var captureSession = AVCaptureSession()
    @State private var photoOutput = AVCapturePhotoOutput()
    @State private var isSessionRunning = false
    @State private var showPhotoPicker = false
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            Color.aceBlack.ignoresSafeArea()

            if cameraManager.isCameraAuthorized && isSessionRunning {
                CameraPreview(session: captureSession)
                    .ignoresSafeArea()
            } else {
                VStack(spacing: 16) {
                    Image(systemName: "camera.fill")
                        .font(.system(size: 48))
                        .foregroundColor(.aceSecondary)
                    Text("Camera access required")
                        .font(.aceBody(16))
                        .foregroundColor(.aceSecondary)
                    Button("Grant Access") {
                        Task { await cameraManager.requestCameraAccess() }
                    }
                    .font(.aceBody(16, weight: .semibold))
                    .foregroundColor(.acePremium)
                }
            }

            // Controls overlay
            VStack {
                // Top bar
                HStack {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(width: 40, height: 40)
                            .background(.ultraThinMaterial)
                            .clipShape(Circle())
                    }
                    Spacer()
                }
                .padding()

                Spacer()

                // Bottom controls
                HStack(spacing: 40) {
                    // Photo library
                    Button {
                        showPhotoPicker = true
                    } label: {
                        Image(systemName: "photo.on.rectangle")
                            .font(.system(size: 24))
                            .foregroundColor(.white)
                            .frame(width: 48, height: 48)
                    }

                    // Capture button
                    Button {
                        capturePhoto()
                    } label: {
                        Circle()
                            .strokeBorder(.white, lineWidth: 4)
                            .frame(width: 72, height: 72)
                            .overlay(
                                Circle()
                                    .fill(.white)
                                    .frame(width: 60, height: 60)
                            )
                    }

                    // Flip camera
                    Button {
                        // Toggle front/back camera
                    } label: {
                        Image(systemName: "camera.rotate")
                            .font(.system(size: 24))
                            .foregroundColor(.white)
                            .frame(width: 48, height: 48)
                    }
                }
                .padding(.bottom, 40)
            }
        }
        .task {
            await cameraManager.requestCameraAccess()
            if cameraManager.isCameraAuthorized {
                setupCaptureSession()
            }
        }
    }

    private func setupCaptureSession() {
        guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
              let input = try? AVCaptureDeviceInput(device: device) else { return }

        captureSession.beginConfiguration()
        if captureSession.canAddInput(input) {
            captureSession.addInput(input)
        }
        if captureSession.canAddOutput(photoOutput) {
            captureSession.addOutput(photoOutput)
        }
        captureSession.commitConfiguration()

        Task.detached {
            captureSession.startRunning()
            await MainActor.run { isSessionRunning = true }
        }
    }

    private func capturePhoto() {
        let settings = AVCapturePhotoSettings()
        photoOutput.capturePhoto(with: settings, delegate: PhotoCaptureDelegate.shared)
    }
}

// MARK: - Photo Capture Delegate

final class PhotoCaptureDelegate: NSObject, AVCapturePhotoCaptureDelegate {
    static let shared = PhotoCaptureDelegate()

    func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
        guard let data = photo.fileDataRepresentation(),
              let image = UIImage(data: data) else { return }

        // Save to photo library
        Task { @MainActor in
            let saved = await CameraManager().saveImageToLibrary(image)
            print("[ACE] Photo saved: \(saved)")
        }
    }
}
