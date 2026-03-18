import SwiftUI

struct CreateActivityView: View {
    @ObservedObject var viewModel: EventsViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var formData = CreateEventFormData()
    @State private var isSubmitting = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    FormField(label: "Title", text: $formData.title, placeholder: "Event name")

                    // Type Picker
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Type")
                            .font(.aceBody(14, weight: .medium))
                            .foregroundColor(.aceSecondary)
                        HStack(spacing: 8) {
                            ForEach(["SINGLE", "DOUBLES", "TRAINING"], id: \.self) { type in
                                SortChip(
                                    label: type.capitalized,
                                    isSelected: formData.type == type
                                ) {
                                    formData.type = type
                                }
                            }
                        }
                    }

                    FormField(label: "Location", text: $formData.location, placeholder: "Tennis center name")
                    FormField(label: "Date", text: $formData.date, placeholder: "2026-03-20")
                    FormField(label: "Time", text: $formData.time, placeholder: "15:00")
                    FormField(label: "Level", text: $formData.level, placeholder: "NTRP 3.0-4.0")
                    FormField(label: "Spots", text: $formData.spots, placeholder: "4")
                    FormField(label: "Description", text: $formData.description, placeholder: "Tell players what to expect...", isMultiline: true)
                }
                .padding()
            }
            .background(Color.aceBase)
            .navigationTitle("Create Event")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(.aceSecondary)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button {
                        Task {
                            isSubmitting = true
                            let success = await viewModel.createEvent(formData)
                            isSubmitting = false
                            if success { dismiss() }
                        }
                    } label: {
                        if isSubmitting {
                            ProgressView().tint(.acePremium)
                        } else {
                            Text("Create")
                                .font(.aceBody(16, weight: .semibold))
                                .foregroundColor(.acePremium)
                        }
                    }
                    .disabled(formData.title.isEmpty || isSubmitting)
                }
            }
        }
    }
}

// MARK: - Form Field

struct FormField: View {
    let label: String
    @Binding var text: String
    let placeholder: String
    var isMultiline: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(label)
                .font(.aceBody(14, weight: .medium))
                .foregroundColor(.aceSecondary)

            if isMultiline {
                TextEditor(text: $text)
                    .font(.aceBody(15))
                    .foregroundColor(.acePrimary)
                    .scrollContentBackground(.hidden)
                    .frame(minHeight: 80)
                    .padding(12)
                    .background(Color.aceSurface)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            } else {
                TextField(placeholder, text: $text)
                    .font(.aceBody(15))
                    .foregroundColor(.acePrimary)
                    .padding(12)
                    .background(Color.aceSurface)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
    }
}
