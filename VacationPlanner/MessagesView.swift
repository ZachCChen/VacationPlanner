import SwiftUI

struct TripChatView: View {
    @Environment(AppStore.self) private var store
    let tripID: UUID

    @State private var draft = ""
    @State private var replyingTo: String? = nil

    private var trip: Trip? { store.trips.first { $0.id == tripID } }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                LazyVStack(spacing: 8) {
                    ForEach(trip?.messages ?? []) { msg in
                        bubble(msg)
                    }
                }
                .padding()
            }

            if let replyingTo {
                HStack {
                    Text("Replying to: \(replyingTo)").font(.caption)
                    Spacer()
                    Button { self.replyingTo = nil } label: { Image(systemName: "xmark.circle.fill") }
                }
                .padding(.horizontal)
                .padding(.vertical, 4)
                .background(Color(.secondarySystemBackground))
            }

            HStack {
                Menu {
                    ForEach(trip?.suggestions ?? []) { s in
                        Button(s.title) { replyingTo = s.title }
                    }
                } label: {
                    Image(systemName: "lightbulb")
                }
                TextField("Message", text: $draft)
                    .textFieldStyle(.roundedBorder)
                Button {
                    store.send(tripID: tripID, text: draft, replyingTo: replyingTo)
                    draft = ""
                    replyingTo = nil
                } label: {
                    Image(systemName: "arrow.up.circle.fill").font(.title2)
                }
                .disabled(draft.isEmpty)
            }
            .padding()
        }
        .navigationTitle(trip?.name ?? "Chat")
        .navigationBarTitleDisplayMode(.inline)
    }

    @ViewBuilder
    private func bubble(_ msg: ChatMessage) -> some View {
        let mine = msg.sender == store.currentUser
        HStack {
            if mine { Spacer() }
            VStack(alignment: mine ? .trailing : .leading, spacing: 2) {
                if !mine {
                    Text(msg.sender).font(.caption).foregroundStyle(.secondary)
                }
                if let r = msg.replyingTo {
                    Text("↩︎ \(r)").font(.caption2).foregroundStyle(.secondary)
                }
                Text(msg.text)
                    .padding(10)
                    .background(mine ? Color.blue : Color(.systemGray5))
                    .foregroundStyle(mine ? .white : .primary)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
            }
            if !mine { Spacer() }
        }
    }
}

#Preview {
    let store = AppStore()
    return NavigationStack {
        TripChatView(tripID: store.trips[0].id)
    }
    .environment(store)
}
