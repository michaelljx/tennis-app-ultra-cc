import SwiftUI
import AVFoundation
import UIKit

// ============================================================
// CVRecordingView — ACE Tennis App (iOS)
// Full-screen CV-enabled recording view with skeleton overlay
// ============================================================

struct CVRecordingView: View {
    @StateObject private var viewModel = RecordingViewModel()
    @Environment(\.dismiss) private var dismiss
    @State private var sessionSummary: SessionSummary?

    var body: some View {
        ZStack {
            // Camera preview
            CVCameraPreview(session: viewModel.captureSession)
                .ignoresSafeArea()
                .onAppear {
                    // Start camera preview when view appears
                    viewModel.startCameraPreview()
                }

            // Skeleton overlay
            if viewModel.showSkeletonOverlay,
               let keypoints = viewModel.currentKeypoints {
                GeometryReader { geometry in
                    SkeletonOverlayView(
                        keypoints: keypoints,
                        viewSize: geometry.size
                    )
                }
                .ignoresSafeArea()
            }

            // UI Overlay
            VStack {
                // Top bar
                topBar

                Spacer()

                // Stroke classification badge
                if let stroke = viewModel.latestStroke {
                    strokeBadge(stroke)
                        .transition(.scale.combined(with: .opacity))
                }

                Spacer()

                // Bottom controls
                bottomControls
            }
            .padding()
        }
        .preferredColorScheme(.dark)
        .sheet(item: $sessionSummary) { summary in
            SessionSummarySheet(summary: summary) {
                sessionSummary = nil
                dismiss()
            }
        }
        .alert("Error", isPresented: .constant(viewModel.errorMessage != nil)) {
            Button("OK") {
                viewModel.errorMessage = nil
            }
        } message: {
            if let error = viewModel.errorMessage {
                Text(error)
            }
        }
    }

    // MARK: - Top Bar

    private var topBar: some View {
        HStack {
            // Close button
            Button {
                Task {
                    if viewModel.isRecording {
                        _ = await viewModel.stopRecording()
                    }
                    dismiss()
                }
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.aceContrast)
                    .frame(width: 44, height: 44)
                    .background(Color.aceBlack.opacity(0.4))
                    .clipShape(Circle())
            }

            Spacer()

            // Demo Mode badge — shown when real model failed to load
            if viewModel.isUsingMockClassifier {
                HStack(spacing: 4) {
                    Image(systemName: "waveform.slash")
                        .font(.system(size: 11))
                    Text("DEMO MODE")
                        .font(.aceMono(11, weight: .semibold))
                        .tracking(0.5)
                }
                .foregroundColor(.aceContrast.opacity(0.7))
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(Color.aceBlack.opacity(0.5))
                .clipShape(Capsule())
            }

            // Timer
            if viewModel.isRecording {
                HStack(spacing: 8) {
                    Circle()
                        .fill(Color.aceError)
                        .frame(width: 8, height: 8)

                    Text(formatDuration(viewModel.elapsedTime))
                        .font(.system(size: 16, weight: .medium, design: .monospaced))
                        .foregroundColor(.aceContrast)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(Color.aceBlack.opacity(0.5))
                .cornerRadius(20)
            }

            Spacer()

            // Settings menu
            Menu {
                Button {
                    viewModel.toggleSkeletonOverlay()
                } label: {
                    Label(
                        viewModel.showSkeletonOverlay ? "Hide Skeleton" : "Show Skeleton",
                        systemImage: viewModel.showSkeletonOverlay ? "eye.slash" : "eye"
                    )
                }

                // Debug: latency indicator
                if viewModel.averageLatencyMs > 0 {
                    Text("Latency: \(Int(viewModel.averageLatencyMs))ms")
                }
            } label: {
                Image(systemName: "ellipsis")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.aceContrast)
                    .frame(width: 44, height: 44)
                    .background(Color.aceBlack.opacity(0.4))
                    .clipShape(Circle())
            }
        }
    }

    // MARK: - Stroke Badge

    private func strokeBadge(_ stroke: StrokeEvent) -> some View {
        VStack(spacing: 4) {
            Text(stroke.strokeType.rawValue.capitalized)
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.aceContrast)

            Text("\(Int(stroke.confidence * 100))%")
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.aceContrast.opacity(0.8))
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.acePremium.opacity(0.9))
        )
    }

    // MARK: - Bottom Controls

    private var bottomControls: some View {
        VStack(spacing: 20) {
            // Stroke counter
            if viewModel.isRecording {
                HStack(spacing: 12) {
                    Image(systemName: "figure.tennis")
                        .font(.system(size: 20))
                        .foregroundColor(.acePremium)

                    Text("\(viewModel.strokeEvents.count) strokes")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.aceContrast)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .background(Color.aceBlack.opacity(0.5))
                .cornerRadius(20)
            }

            // Mode selector
            if !viewModel.isRecording {
                Picker("Mode", selection: $viewModel.recordingMode) {
                    ForEach(RecordingMode.allCases, id: \.self) { mode in
                        Text(mode.rawValue).tag(mode)
                    }
                }
                .pickerStyle(.segmented)
                .frame(maxWidth: 300)
            }

            // Record button
            Button {
                Task {
                    if viewModel.isRecording {
                        let summary = await viewModel.stopRecording()
                        if let summary {
                            NotificationCenter.default.post(name: .cvSessionDidUpdate, object: nil)
                            sessionSummary = summary
                        }
                    } else {
                        await viewModel.startRecording()
                    }
                }
            } label: {
                ZStack {
                    Circle()
                        .fill(viewModel.isRecording ? Color.aceError : Color.aceContrast)
                        .frame(width: 70, height: 70)

                    if viewModel.isRecording {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.aceContrast)
                            .frame(width: 24, height: 24)
                    }
                }
            }
            .disabled(!viewModel.isConfigured)
        }
    }

    // MARK: - Helpers

    private func formatDuration(_ duration: TimeInterval) -> String {
        let minutes = Int(duration) / 60
        let seconds = Int(duration) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

// MARK: - Session Summary Sheet

struct SessionSummarySheet: View {
    let summary: SessionSummary
    let onDone: () -> Void

    private func formatDuration(_ t: TimeInterval) -> String {
        let m = Int(t) / 60; let s = Int(t) % 60
        return String(format: "%02d:%02d", m, s)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Hero stat
                    VStack(spacing: 4) {
                        Text("\(summary.totalStrokes)")
                            .font(.aceMono(56, weight: .bold))
                            .foregroundColor(.acePrimary)
                        Text("Total Strokes")
                            .font(.aceBody(15))
                            .foregroundColor(.aceSecondary)
                    }
                    .padding(.top, 8)

                    // Duration + Confidence row
                    HStack(spacing: 0) {
                        VStack(spacing: 4) {
                            Text(formatDuration(summary.duration))
                                .font(.aceMono(22, weight: .semibold))
                                .foregroundColor(.acePrimary)
                            Text("Duration")
                                .font(.aceBody(12))
                                .foregroundColor(.aceSecondary)
                        }
                        .frame(maxWidth: .infinity)

                        Divider().frame(height: 36)

                        VStack(spacing: 4) {
                            Text("\(Int(summary.averageConfidence * 100))%")
                                .font(.aceMono(22, weight: .semibold))
                                .foregroundColor(.acePremiumText)
                            Text("Avg Confidence")
                                .font(.aceBody(12))
                                .foregroundColor(.aceSecondary)
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .padding(16)
                    .aceCard()
                    .padding(.horizontal)

                    // Stroke breakdown
                    if !summary.strokeBreakdown.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Stroke Breakdown")
                                .font(.aceBody(15, weight: .semibold))
                                .foregroundColor(.acePrimary)

                            ForEach(StrokeType.allCases.filter { $0 != .invalid }, id: \.self) { type in
                                let count = summary.strokeBreakdown[type] ?? 0
                                let total = max(summary.totalStrokes, 1)
                                HStack(spacing: 10) {
                                    Text(type.rawValue.capitalized)
                                        .font(.aceBody(14))
                                        .foregroundColor(.acePrimary)
                                        .frame(width: 80, alignment: .leading)
                                    GeometryReader { geo in
                                        RoundedRectangle(cornerRadius: 4)
                                            .fill(Color.acePremium.opacity(0.3))
                                            .overlay(alignment: .leading) {
                                                RoundedRectangle(cornerRadius: 4)
                                                    .fill(Color.acePremium)
                                                    .frame(width: geo.size.width * CGFloat(count) / CGFloat(total))
                                            }
                                    }
                                    .frame(height: 8)
                                    Text("\(count)")
                                        .font(.aceMono(13, weight: .semibold))
                                        .foregroundColor(.aceSecondary)
                                        .frame(width: 28, alignment: .trailing)
                                }
                            }
                        }
                        .padding(16)
                        .aceCard()
                        .padding(.horizontal)
                    }

                    Text("Model: \(summary.modelVersion)")
                        .font(.aceMono(11))
                        .foregroundColor(.aceSecondary.opacity(0.6))
                }
                .padding(.bottom, 40)
            }
            .background(Color.aceBase)
            .navigationTitle("Session Complete")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { onDone() }
                        .font(.aceBody(15, weight: .semibold))
                        .foregroundColor(.acePremiumText)
                }
            }
        }
    }
}

// MARK: - CVCameraPreview

struct CVCameraPreview: UIViewRepresentable {
    let session: AVCaptureSession

    func makeUIView(context: Context) -> UIView {
        let view = UIView(frame: .zero)
        view.backgroundColor = .black

        let previewLayer = AVCaptureVideoPreviewLayer(session: session)
        previewLayer.videoGravity = .resizeAspectFill
        view.layer.addSublayer(previewLayer)

        context.coordinator.previewLayer = previewLayer

        return view
    }

    func updateUIView(_ uiView: UIView, context: Context) {
        if let previewLayer = context.coordinator.previewLayer {
            DispatchQueue.main.async {
                previewLayer.frame = uiView.bounds
            }
        }
    }

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    class Coordinator {
        var previewLayer: AVCaptureVideoPreviewLayer?
    }
}
