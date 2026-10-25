import SwiftUI

struct FeedbackSheet: View {
    var onSubmit: (Feedback) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var rating = 3
    @State private var difficulty: Difficulty = .justRight
    @State private var note = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("How did it feel?") {
                    HStack {
                        ForEach(1...5, id: \.self) { value in
                            Button {
                                rating = value
                            } label: {
                                Image(systemName: value <= rating ? "star.fill" : "star")
                                    .font(.title2)
                            }
                            .buttonStyle(.plain)
                            .foregroundStyle(Color.accentColor)
                            .accessibilityLabel("\(value) star\(value == 1 ? "" : "s")")
                        }
                    }
                    .frame(maxWidth: .infinity)
                }

                Section("Difficulty") {
                    Picker("Difficulty", selection: $difficulty) {
                        ForEach(Difficulty.allCases) { Text($0.label).tag($0) }
                    }
                    .pickerStyle(.segmented)
                }

                Section("Notes") {
                    TextField("Optional", text: $note, axis: .vertical)
                        .lineLimit(3...6)
                }
            }
            .navigationTitle("Session complete")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Skip") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        onSubmit(Feedback(rating: rating, difficulty: difficulty,
                                          note: note.trimmingCharacters(in: .whitespacesAndNewlines)))
                    }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}

#Preview {
    FeedbackSheet { _ in }
}
