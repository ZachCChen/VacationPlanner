import SwiftUI

struct TripDetailView: View {
    @Environment(AppStore.self) private var store
    let tripID: UUID

    @State private var showSuggestionCreator = false

    private var trip: Trip? {
        store.trips.first { $0.id == tripID }
    }

    var body: some View {
        if let trip {
            let confirmed = trip.suggestions.filter { store.isConfirmed($0) }
            let pending = trip.suggestions.filter { !store.isConfirmed($0) }

            List {
                Section("Confirmed Itinerary") {
                    if confirmed.isEmpty {
                        Text("Nothing confirmed yet. Vote on suggestions!")
                            .foregroundStyle(.secondary)
                    }
                    ForEach(confirmed) { s in
                        SuggestionRow(tripID: tripID, suggestion: s, confirmed: true)
                    }
                }
                Section("Needs a Decision") {
                    if pending.isEmpty {
                        Text("No open suggestions.")
                            .foregroundStyle(.secondary)
                    }
                    ForEach(pending) { s in
                        SuggestionRow(tripID: tripID, suggestion: s, confirmed: false)
                    }
                }
            }
            .contentMargins(.bottom, 80, for: .scrollContent) // room for the button
            .navigationTitle(trip.name)
            .navigationBarTitleDisplayMode(.inline)
            .onAppear { store.lastTripID = tripID }
            .overlay(alignment: .bottomTrailing) { suggestButton }
            .sheet(isPresented: $showSuggestionCreator) {
                SuggestionCreatorView(tripID: tripID)
            }
        } else {
            Text("Trip not found")
        }
    }

    /// The only action left on this page: create a suggestion.
    private var suggestButton: some View {
        Button {
            showSuggestionCreator = true
        } label: {
            Label("Suggest", systemImage: "plus")
                .font(.headline)
                .padding(.horizontal, 20)
                .padding(.vertical, 14)
                .background(Color.accentColor, in: Capsule())
                .foregroundStyle(.white)
                .shadow(color: .black.opacity(0.2), radius: 8, y: 4)
        }
        .padding(20)
    }
}

struct SuggestionRow: View {
    @Environment(AppStore.self) private var store
    let tripID: UUID
    let suggestion: Suggestion
    let confirmed: Bool

    var body: some View {
        HStack {
            Image(systemName: confirmed ? "checkmark.circle.fill" : "circle.dashed")
                .foregroundStyle(confirmed ? .green : .orange)
            VStack(alignment: .leading) {
                Text(suggestion.title).font(.headline)
                Text("\(suggestion.category) • suggested by \(suggestion.author)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Button {
                store.toggleVote(tripID: tripID, suggestionID: suggestion.id)
            } label: {
                let voted = suggestion.voters.contains(store.currentUser)
                Label("\(suggestion.voters.count)", systemImage: voted ? "hand.thumbsup.fill" : "hand.thumbsup")
            }
            .buttonStyle(.bordered)
        }
    }
}

#Preview {
    let store = AppStore()
    return NavigationStack {
        TripDetailView(tripID: store.trips[0].id)
    }
    .environment(store)
}
