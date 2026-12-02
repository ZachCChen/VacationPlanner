import SwiftUI

struct TripTabView: View {
    let tripID: UUID

    var body: some View {
        TabView {
            TripDetailView(tripID: tripID)
                .tabItem { Label("Itinerary", systemImage: "list.bullet.rectangle") }

            ResearchView(tripID: tripID)
                .tabItem { Label("Research", systemImage: "magnifyingglass") }

            TripMapView(tripID: tripID)
                .tabItem { Label("Map", systemImage: "map") }

            TripChatView(tripID: tripID)
                .tabItem { Label("Messages", systemImage: "message") }
        }
    }
}

#Preview {
    let store = AppStore()
    return NavigationStack {
        TripTabView(tripID: store.trips[0].id)
    }
    .environment(store)
}
