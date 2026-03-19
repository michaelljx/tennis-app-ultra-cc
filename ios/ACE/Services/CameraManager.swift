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
    @State private var recordingMode: RecordingMode = .training
    @State private var isRecording = false
    @State private var elapsedTime: TimeInterval = 0
    @State private var timer: Timer?
    @State private var showSettings = false
    @Environment(\.dismiss) private var dismiss

    private var formattedTime: String {
        let hours = Int(elapsedTime) / 3600
        let minutes = (Int(elapsedTime) % 3600) / 60
        let seconds = Int(elapsedTime) % 60
        return String(format: "%02d:%02d:%02d", hours, minutes, seconds)
    }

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

            // Alignment Guide Overlay
            if cameraManager.isCameraAuthorized && isSessionRunning {
                AlignmentGuideOverlay()
            }

            // Controls overlay
            VStack(spacing: 0) {
                // Top bar — close + timer + settings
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

                    // Timer display
                    HStack(spacing: 6) {
                        if isRecording {
                            Circle()
                                .fill(Color.aceError)
                                .frame(width: 8, height: 8)
                                .modifier(PulsingModifier())
                        }
                        Text(formattedTime)
                            .font(.aceMono(16, weight: .semibold))
                            .foregroundColor(.white)
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(.ultraThinMaterial)
                    .clipShape(Capsule())

                    Spacer()

                    // Settings button
                    Button { showSettings = true } label: {
                        Image(systemName: "gearshape")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(width: 40, height: 40)
                            .background(.ultraThinMaterial)
                            .clipShape(Circle())
                    }
                }
                .padding()

                Spacer()

                // Bottom controls
                VStack(spacing: 20) {
                    // Mode selector
                    HStack(spacing: 0) {
                        ForEach(RecordingMode.allCases, id: \.self) { mode in
                            Button {
                                withAnimation(.easeInOut(duration: 0.2)) {
                                    recordingMode = mode
                                }
                            } label: {
                                Text(mode.rawValue)
                                    .font(.aceBody(14, weight: recordingMode == mode ? .semibold : .regular))
                                    .foregroundColor(recordingMode == mode ? .aceBlack : .white.opacity(0.7))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 10)
                                    .background(recordingMode == mode ? Color.acePremium : Color.clear)
                                    .clipShape(Capsule())
                            }
                        }
                    }
                    .padding(4)
                    .background(.ultraThinMaterial)
                    .clipShape(Capsule())
                    .padding(.horizontal, 40)

                    // Record button group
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

                        // Record / Capture button
                        Button {
                            toggleRecording()
                        } label: {
                            ZStack {
                                Circle()
                                    .strokeBorder(.white, lineWidth: 4)
                                    .frame(width: 72, height: 72)

                                if isRecording {
                                    RoundedRectangle(cornerRadius: 6)
                                        .fill(Color.aceError)
                                        .frame(width: 28, height: 28)
                                } else {
                                    Circle()
                                        .fill(Color.aceError)
                                        .frame(width: 60, height: 60)
                                }
                            }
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
        }
        .task {
            await cameraManager.requestCameraAccess()
            if cameraManager.isCameraAuthorized {
                setupCaptureSession()
            }
        }
        .onDisappear {
            stopTimer()
        }
        .sheet(isPresented: $showSettings) {
            CameraSettingsSheet()
                .presentationDetents([.medium])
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

    private func toggleRecording() {
        if isRecording {
            stopTimer()
            isRecording = false
            // Capture photo as snapshot
            capturePhoto()
        } else {
            isRecording = true
            elapsedTime = 0
            startTimer()
        }
    }

    private func startTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            elapsedTime += 1
        }
    }

    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }

    private func capturePhoto() {
        let settings = AVCapturePhotoSettings()
        photoOutput.capturePhoto(with: settings, delegate: PhotoCaptureDelegate.shared)
    }
}

// MARK: - Alignment Guide Overlay

private struct AlignmentGuideOverlay: View {
    var body: some View {
        ZStack {
            // Dashed rectangle
            RoundedRectangle(cornerRadius: 12)
                .strokeBorder(style: StrokeStyle(lineWidth: 2, dash: [8, 6]))
                .foregroundColor(.white.opacity(0.4))
                .padding(.horizontal, 40)
                .padding(.vertical, 120)

            // Text label
            VStack {
                Spacer()
                Text("Align Court Here")
                    .font(.aceBody(14, weight: .medium))
                    .foregroundColor(.white.opacity(0.5))
                    .padding(.bottom, 140)
            }
        }
        .allowsHitTesting(false)
    }
}

// MARK: - Pulsing Modifier

private struct PulsingModifier: ViewModifier {
    @State private var isPulsing = false

    func body(content: Content) -> some View {
        content
            .opacity(isPulsing ? 0.3 : 1.0)
            .onAppear {
                withAnimation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true)) {
                    isPulsing = true
                }
            }
    }
}

// MARK: - Camera Settings Sheet

private struct CameraSettingsSheet: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section("Video Quality") {
                    Text("1080p HD")
                        .font(.aceBody(15))
                        .foregroundColor(.acePrimary)
                    Text("720p")
                        .font(.aceBody(15))
                        .foregroundColor(.aceSecondary)
                }
                Section("Frame Rate") {
                    Text("30 fps")
                        .font(.aceBody(15))
                        .foregroundColor(.acePrimary)
                    Text("60 fps")
                        .font(.aceBody(15))
                        .foregroundColor(.aceSecondary)
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color.aceBase)
            .navigationTitle("Camera Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                        .foregroundColor(.acePremium)
                }
            }
        }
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
