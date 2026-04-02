import SwiftUI
import PhotosUI

struct UploadVideoView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var pickerItem: PhotosPickerItem?
    @State private var selectedFileName: String?
    @State private var sessionDate = Date()
    @State private var duration = ""
    @State private var location = ""
    @State private var sessionType = "Training"
    @State private var isAnalyzing = false
    @State private var processingProgress: Float = 0
    @State private var uploadSessionSummary: SessionSummary?
    @State private var errorMessage: String?

    private let sessionTypes = ["Training", "Singles Match", "Doubles Match", "Rally"]
    private let processor = OfflineVideoProcessor()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Upload Zone — PhotosPicker wraps the tappable area
                    PhotosPicker(
                        selection: $pickerItem,
                        matching: .videos,
                        photoLibrary: .shared()
                    ) {
                        uploadZoneLabel
                    }
                    .padding(.horizontal)
                    .disabled(isAnalyzing)
                    .onChange(of: pickerItem) { newItem in
                        guard newItem != nil else { return }
                        // Generate a timestamped filename since PhotosPicker
                        // doesn't expose the original filename without PHAsset access
                        let stamp = DateFormatter.localizedString(
                            from: Date(), dateStyle: .none, timeStyle: .short
                        ).replacingOccurrences(of: ":", with: "")
                        selectedFileName = "video_\(stamp).mp4"
                    }

                    // Progress bar — shown while analyzing
                    if isAnalyzing {
                        VStack(spacing: 8) {
                            ProgressView(value: processingProgress)
                                .tint(.acePremium)
                            Text("Analyzing… \(Int(processingProgress * 100))%")
                                .font(.aceMono(13))
                                .foregroundColor(.aceSecondary)
                        }
                        .padding(.horizontal)
                    }

                    // Form Fields
                    VStack(spacing: 16) {
                        // Session Type
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Session Type")
                                .font(.aceBody(13))
                                .foregroundColor(.aceSecondary)
                            Menu {
                                ForEach(sessionTypes, id: \.self) { type in
                                    Button(type) { sessionType = type }
                                }
                            } label: {
                                HStack {
                                    Text(sessionType)
                                        .font(.aceBody(15))
                                        .foregroundColor(.acePrimary)
                                    Spacer()
                                    Image(systemName: "chevron.down")
                                        .font(.system(size: 12))
                                        .foregroundColor(.aceSecondary)
                                }
                                .padding(12)
                                .background(Color.acePrimary.opacity(0.05))
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                            }
                        }

                        // Date
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Date")
                                .font(.aceBody(13))
                                .foregroundColor(.aceSecondary)
                            DatePicker("", selection: $sessionDate, displayedComponents: .date)
                                .labelsHidden()
                                .tint(.acePremium)
                        }

                        // Duration
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Duration")
                                .font(.aceBody(13))
                                .foregroundColor(.aceSecondary)
                            TextField("e.g. 1h 30m", text: $duration)
                                .font(.aceBody(15))
                                .foregroundColor(.acePrimary)
                                .padding(12)
                                .background(Color.acePrimary.opacity(0.05))
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        }

                        // Location
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Location")
                                .font(.aceBody(13))
                                .foregroundColor(.aceSecondary)
                            TextField("e.g. Chaoyang Tennis Center", text: $location)
                                .font(.aceBody(15))
                                .foregroundColor(.acePrimary)
                                .padding(12)
                                .background(Color.acePrimary.opacity(0.05))
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                    }
                    .padding(16)
                    .aceCard()
                    .padding(.horizontal)

                    // Analyze Button
                    Button {
                        Task { await runAnalysis() }
                    } label: {
                        Text(isAnalyzing ? "Analyzing..." : "Start Analysis")
                            .font(.aceBody(16, weight: .semibold))
                            .foregroundColor(.aceBlack)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(selectedFileName != nil ? Color.acePremium : Color.acePremium.opacity(0.3))
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                    .disabled(selectedFileName == nil || isAnalyzing)
                    .padding(.horizontal)
                }
                .padding(.bottom, 40)
            }
            .background(Color.aceBase)
            .navigationTitle("Upload Video")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(.aceSecondary)
                }
            }
            .sheet(item: $uploadSessionSummary) { summary in
                SessionSummarySheet(summary: summary) {
                    uploadSessionSummary = nil
                    dismiss()
                }
            }
            .alert("Analysis Failed", isPresented: .constant(errorMessage != nil)) {
                Button("OK") { errorMessage = nil }
            } message: {
                if let msg = errorMessage { Text(msg) }
            }
        }
    }

    // MARK: - Analysis

    private func runAnalysis() async {
        guard let item = pickerItem else { return }
        isAnalyzing = true
        processingProgress = 0

        do {
            // Transfer video data from PhotosPickerItem
            guard let data = try await item.loadTransferable(type: Data.self) else {
                throw OfflineProcessingError.invalidVideo("Could not load video data")
            }

            // Write to a temp file
            let tempURL = FileManager.default.temporaryDirectory
                .appendingPathComponent(UUID().uuidString)
                .appendingPathExtension("mp4")
            try data.write(to: tempURL)

            let summary = try await processor.processVideo(
                url: tempURL,
                mode: sessionType,
                userId: "local",
                onProgress: { progress in
                    processingProgress = progress
                }
            )

            // Clean up temp file
            try? FileManager.default.removeItem(at: tempURL)

            NotificationCenter.default.post(name: .cvSessionDidUpdate, object: nil)
            isAnalyzing = false
            uploadSessionSummary = summary

        } catch {
            isAnalyzing = false
            errorMessage = error.localizedDescription
        }
    }

    // MARK: - Subviews

    private var uploadZoneLabel: some View {
        VStack(spacing: 12) {
            Image(systemName: selectedFileName != nil ? "checkmark.circle.fill" : "arrow.up.doc")
                .font(.system(size: 32))
                .foregroundColor(selectedFileName != nil ? .aceSuccess : .aceSecondary)

            if let fileName = selectedFileName {
                Text(fileName)
                    .font(.aceMono(13))
                    .foregroundColor(.acePrimary)
                    .lineLimit(1)
                Text("Video selected")
                    .font(.aceBody(12))
                    .foregroundColor(.aceSecondary)
            } else {
                Text("Tap to select video")
                    .font(.aceBody(16, weight: .medium))
                    .foregroundColor(.acePrimary)
                Text("MP4, MOV up to 500MB")
                    .font(.aceBody(13))
                    .foregroundColor(.aceSecondary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
        .background(Color.acePrimary.opacity(0.05))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .strokeBorder(style: StrokeStyle(lineWidth: 2, dash: [8]))
                .foregroundColor(.acePrimary.opacity(0.1))
        )
    }

}
