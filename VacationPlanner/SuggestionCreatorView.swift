import SwiftUI

struct SuggestionCreatorView: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let tripID: UUID

    @State private var title = ""
    @State private var category = "Activity"
    @State private var notes = ""

    private let categories = ["Activity", "Hotel", "Food", "Transport", "Other"]

    var body: some View {
        NavigationStack {
            Form {
                TextField("What's your idea?", text: $title)
                Picker("Category", selection: $category) {
                    ForEach(categories, id: \.self) { Text($0) }
                }
                Section("Notes") {
                    TextField("Details, links, cost...", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }
            }
            .navigationTitle("New Suggestion")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Post") {
                        let s = Suggestion(title: title, category: category,
                                           author: store.currentUser,
                                           voters: [store.currentUser])
                        store.addSuggestion(tripID: tripID, s)
                        dismiss()
                    }
                    .disabled(title.isEmpty)
                }
            }
        }
    }
}

#Preview {
    let store = AppStore()
    SuggestionCreatorView(tripID: store.trips[0].id)
        .environment(store)
}
