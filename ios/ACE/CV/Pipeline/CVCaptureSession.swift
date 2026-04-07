import Foundation
import AVFoundation
import UIKit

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

    // MARK: - Video File Recording (AVAssetWriter)

    private var assetWriter: AVAssetWriter?
    private var assetWriterInput: AVAssetWriterInput?
    private var pixelBufferAdaptor: AVAssetWriterInputPixelBufferAdaptor?
    private var isWriting = false
    private var writerSessionStarted = false
    private(set) var recordedVideoURL: URL?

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

    // MARK: - Video File Recording

    /// Start recording video frames to a file in Documents/cv_videos/.
    /// Pass the current device orientation so the video is stored upright.
    func startRecordingToFile(orientation: UIDeviceOrientation = .portrait) {
        let dir = CVVideoStorage.directory
        let fileName = UUID().uuidString + ".mp4"
        let fileURL = dir.appendingPathComponent(fileName)
        recordedVideoURL = fileURL

        do {
            assetWriter = try AVAssetWriter(outputURL: fileURL, fileType: .mp4)
        } catch {
            print("[ACE CV] Failed to create AVAssetWriter: \(error)")
            return
        }

        let settings: [String: Any] = [
            AVVideoCodecKey: AVVideoCodecType.h264,
            AVVideoWidthKey: 1280,
            AVVideoHeightKey: 720,
            AVVideoCompressionPropertiesKey: [
                AVVideoAverageBitRateKey: 2_000_000,
                AVVideoProfileLevelKey: AVVideoProfileLevelH264HighAutoLevel,
            ],
        ]
        let input = AVAssetWriterInput(mediaType: .video, outputSettings: settings)
        input.expectsMediaDataInRealTime = true

        // Embed rotation so the video plays upright on any player.
        // The camera sensor delivers landscape buffers; we rotate to match recording orientation.
        input.transform = videoTransform(for: orientation)

        assetWriterInput = input

        let adaptor = AVAssetWriterInputPixelBufferAdaptor(
            assetWriterInput: input,
            sourcePixelBufferAttributes: [
                kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA,
                kCVPixelBufferWidthKey as String: 1280,
                kCVPixelBufferHeightKey as String: 720,
            ]
        )
        pixelBufferAdaptor = adaptor

        if let writer = assetWriter, writer.canAdd(input) {
            writer.add(input)
            writer.startWriting()
            writerSessionStarted = false
            isWriting = true
        }
    }

    // MARK: - Orientation Transform

    /// Maps device orientation → CGAffineTransform for the video track.
    /// The camera sensor always outputs landscape-right buffers.
    private func videoTransform(for orientation: UIDeviceOrientation) -> CGAffineTransform {
        switch orientation {
        case .landscapeRight:
            // Landscape right (home button on right) — sensor default, no rotation
            return .identity
        case .landscapeLeft:
            // Landscape left (home button on left) — rotate 180°
            return CGAffineTransform(rotationAngle: .pi)
        case .portraitUpsideDown:
            // Portrait upside-down — rotate 270° (−90°)
            return CGAffineTransform(rotationAngle: -.pi / 2)
        default:
            // Portrait (most common) and .unknown (before first orientation event) — rotate 90°
            // UIDevice.current.orientation requires beginGeneratingDeviceOrientationNotifications();
            // if it hasn't fired yet, we default to portrait which covers the vast majority of use.
            return CGAffineTransform(rotationAngle: .pi / 2)
        }
    }

    /// Stop recording and finalize the video file.
    func stopRecordingToFile() async -> URL? {
        guard isWriting, let writer = assetWriter else { return nil }
        isWriting = false

        assetWriterInput?.markAsFinished()
        await writer.finishWriting()

        let url = writer.status == .completed ? recordedVideoURL : nil
        assetWriter = nil
        assetWriterInput = nil
        pixelBufferAdaptor = nil
        return url
    }
}

// MARK: - AVCaptureVideoDataOutputSampleBufferDelegate

extension CVCaptureSession: AVCaptureVideoDataOutputSampleBufferDelegate {
    func captureOutput(
        _ output: AVCaptureOutput,
        didOutput sampleBuffer: CMSampleBuffer,
        from connection: AVCaptureConnection
    ) {
        // Write frame to video file if recording
        if isWriting, let writer = assetWriter, let adaptor = pixelBufferAdaptor,
           writer.status == .writing, adaptor.assetWriterInput.isReadyForMoreMediaData,
           let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) {
            let timestamp = CMSampleBufferGetPresentationTimeStamp(sampleBuffer)
            if !writerSessionStarted {
                writer.startSession(atSourceTime: timestamp)
                writerSessionStarted = true
            }
            adaptor.append(pixelBuffer, withPresentationTime: timestamp)
        }

        delegate?.captureSession(self, didOutput: sampleBuffer)
    }
}
