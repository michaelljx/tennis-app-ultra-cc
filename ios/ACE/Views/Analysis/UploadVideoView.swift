import SwiftUI

struct UploadVideoView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var selectedFileName: String?
    @State private var sessionDate = Date()
    @State private var duration = ""
    @State private var location = ""
    @State private var sessionType = "Training"
    @State private var isAnalyzing = false

    private let sessionTypes = ["Training", "Singles Match", "Doubles Match", "Rally"]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Upload Zone
                    Button {
                        // Simulate file pick
                        selectedFileName = "tennis_session_20260318.mp4"
                    } label: {
                        VStack(spacing: 12) {
                            Image(systemName: selectedFileName != nil ? "checkmark.circle.fill" : "arrow.up.doc")
                                .font(.system(size: 32))
                                .foregroundColor(selectedFileName != nil ? .aceSuccess : .aceSecondary)

                            if let fileName = selectedFileName {
                                Text(fileName)
                                    .font(.aceMono(13))
                                    .foregroundColor(.acePrimary)
                                Text("42.5 MB")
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
                    .padding(.horizontal)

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
                        isAnalyzing = true
                        // Simulate analysis
                        Task {
                            try? await Task.sleep(nanoseconds: 2_000_000_000)
                            isAnalyzing = false
                            dismiss()
                        }
                    } label: {
                        HStack {
                            if isAnalyzing {
                                ProgressView()
                                    .tint(.aceBlack)
                                    .scaleEffect(0.8)
                            }
                            Text(isAnalyzing ? "Analyzing..." : "Start Analysis")
                                .font(.aceBody(16, weight: .semibold))
                        }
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
        }
    }
}
