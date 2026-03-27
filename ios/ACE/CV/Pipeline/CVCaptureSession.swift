import Foundation
import AVFoundation

// ============================================================
// CVCaptureSession — ACE Tennis App (iOS)
// Dedicated AVCaptureSession for CV frame-by-frame processing
// Separate from CameraManager (which handles photo capture)
// ============================================================

protocol CVCaptureSessionDelegate: AnyObject {
    func captureSession(_ session: CVCaptureSession, didOutput sampleBuffer: CMSampleBuffer)
}

final class CVCaptureSession: NSObject {
    weak var delegate: CVCaptureSessionDelegate?

    let captureSession = AVCaptureSession()
    private let videoDataOutput = AVCaptureVideoDataOutput()
    private let processingQueue = DispatchQueue(label: "com.ace.cv.capture", qos: .userInitiated)

    var previewLayer: AVCaptureVideoPreviewLayer {
        AVCaptureVideoPreviewLayer(session: captureSession)
    }

    /// Configure capture session with specified camera position and frame rate
    func configure(position: AVCaptureDevice.Position = .back, fps: Int = 30) throws {
        captureSession.beginConfiguration()
        defer { captureSession.commitConfiguration() }

        // Set session preset
        if captureSession.canSetSessionPreset(.hd1280x720) {
            captureSession.sessionPreset = .hd1280x720
        }

        // Add video input
        guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: position) else {
            throw CVPipelineError.cameraUnavailable
        }

        // Configure frame rate
        try device.lockForConfiguration()
        device.activeVideoMinFrameDuration = CMTime(value: 1, timescale: CMTimeScale(fps))
        device.activeVideoMaxFrameDuration = CMTime(value: 1, timescale: CMTimeScale(fps))
        device.unlockForConfiguration()

        let input = try AVCaptureDeviceInput(device: device)
        guard captureSession.canAddInput(input) else {
            throw CVPipelineError.invalidConfiguration
        }
        captureSession.addInput(input)

        // Configure video data output
        videoDataOutput.videoSettings = [
            kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA
        ]
        videoDataOutput.alwaysDiscardsLateVideoFrames = true
        videoDataOutput.setSampleBufferDelegate(self, queue: processingQueue)

        guard captureSession.canAddOutput(videoDataOutput) else {
            throw CVPipelineError.invalidConfiguration
        }
        captureSession.addOutput(videoDataOutput)
    }

    func start() {
        guard !captureSession.isRunning else { return }
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            self?.captureSession.startRunning()
        }
    }

    func stop() {
        guard captureSession.isRunning else { return }
        captureSession.stopRunning()
    }
}

// MARK: - AVCaptureVideoDataOutputSampleBufferDelegate

extension CVCaptureSession: AVCaptureVideoDataOutputSampleBufferDelegate {
    func captureOutput(
        _ output: AVCaptureOutput,
        didOutput sampleBuffer: CMSampleBuffer,
        from connection: AVCaptureConnection
    ) {
        delegate?.captureSession(self, didOutput: sampleBuffer)
    }
}
