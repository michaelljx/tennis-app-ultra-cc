import SwiftUI

struct CreateActivityView: View {
    @ObservedObject var viewModel: EventsViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var formData = CreateEventFormData()
    @State private var selectedDate: Date = Date()
    @State private var selectedTime: Date = Date()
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

                    // Date Picker
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Date")
                            .font(.aceBody(14, weight: .medium))
                            .foregroundColor(.aceSecondary)
                        DatePicker("Date", selection: $selectedDate, displayedComponents: .date)
                            .datePickerStyle(.compact)
                            .labelsHidden()
                            .tint(.acePremium)
                            .padding(12)
                            .background(Color.aceSurface)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                            .onChange(of: selectedDate) { _, newDate in
                                let formatter = DateFormatter()
                                formatter.dateFormat = "yyyy-MM-dd"
                                formData.date = formatter.string(from: newDate)
                            }
                    }

                    // Time Picker
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Time")
                            .font(.aceBody(14, weight: .medium))
                            .foregroundColor(.aceSecondary)
                        DatePicker("Time", selection: $selectedTime, displayedComponents: .hourAndMinute)
                            .datePickerStyle(.compact)
                            .labelsHidden()
                            .tint(.acePremium)
                            .padding(12)
                            .background(Color.aceSurface)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                            .onChange(of: selectedTime) { _, newTime in
                                let formatter = DateFormatter()
                                formatter.dateFormat = "HH:mm"
                                formData.time = formatter.string(from: newTime)
                            }
                    }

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
                                .foregroundColor(.acePremiumText)
                        }
                    }
                    .disabled(formData.title.isEmpty || isSubmitting)
                }
            }
            .onAppear {
                // Initialize formData dates from default picker values
                let dateFormatter = DateFormatter()
                dateFormatter.dateFormat = "yyyy-MM-dd"
                formData.date = dateFormatter.string(from: selectedDate)

                let timeFormatter = DateFormatter()
                timeFormatter.dateFormat = "HH:mm"
                formData.time = timeFormatter.string(from: selectedTime)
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
