import Foundation
import AVFoundation

// ============================================================
// RecordingViewModel — ACE Tennis App (iOS)
// MVVM bridge between CVPipelineCoordinator and CVRecordingView
// Implements TennisVisionDelegate (CLAUDE.md: only exception in ViewModels/)
// ============================================================

@MainActor
final class RecordingViewModel: ObservableObject, TennisVisionDelegate {

    // MARK: - Published State

    @Published var isRecording = false
    @Published var sessionState: CVSessionState = .idle
    @Published var currentKeypoints: [NormalizedKeypoint]?
    @Published var strokeEvents: [StrokeEvent] = []
    @Published var latestStroke: StrokeEvent?
    @Published var elapsedTime: TimeInterval = 0
    @Published var averageLatencyMs: Double = 0
    @Published var recordingMode: RecordingMode = .training
    @Published var showSkeletonOverlay = true
    @Published var errorMessage: String?
    @Published var isConfigured = false
    @Published var isUsingMockClassifier = false

    // MARK: - Private

    private let pipeline: CVPipelineCoordinator

    var captureSession: AVCaptureSession {
        pipeline.captureSession.captureSession
    }

    // MARK: - Init

    init(classifier: any StrokeClassifier = MockStrokeClassifier()) {
        self.pipeline = CVPipelineCoordinator(classifier: classifier)
        self.pipeline.delegate = self
    }

    // MARK: - Configuration

    /// Configure and start camera preview
    func startCameraPreview() {
        Task { @MainActor in
            do {
                try await pipeline.configure()
                isConfigured = true
                isUsingMockClassifier = pipeline.isUsingMockClassifier
                pipeline.captureSession.start()
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }

    // MARK: - Session Control

    func startRecording() async {
        guard isConfigured, !isRecording else { return }

        let config = CVSessionConfig(
            mode: recordingMode.rawValue,
            modelVersion: pipeline.classifierModelVersion,
            userId: "local"  // Phase 7a: local storage, userId is placeholder
        )

        await pipeline.startSession(config: config)
        isRecording = true
        strokeEvents = []
    }

    func stopRecording() async -> SessionSummary? {
        guard isRecording else { return nil }

        let summary = await pipeline.stopSession()
        isRecording = false
        return summary
    }

    func pauseRecording() {
        pipeline.pauseSession()
    }

    func resumeRecording() {
        pipeline.resumeSession()
    }

    func toggleSkeletonOverlay() {
        showSkeletonOverlay.toggle()
    }

    // MARK: - TennisVisionDelegate

    func didDetectSkeleton(_ keypoints: [NormalizedKeypoint]) {
        currentKeypoints = keypoints
        // Sync duration and latency from pipeline
        elapsedTime = pipeline.sessionDuration
        averageLatencyMs = pipeline.averageLatencyMs
    }

    func didClassifyStroke(_ event: StrokeEvent) {
        latestStroke = event
        strokeEvents.insert(event, at: 0)
    }

    func didUpdateSessionState(_ state: CVSessionState) {
        sessionState = state
        isRecording = (state == .recording)
    }

    func didEncounterError(_ error: CVPipelineError) {
        errorMessage = error.localizedDescription
    }
}
