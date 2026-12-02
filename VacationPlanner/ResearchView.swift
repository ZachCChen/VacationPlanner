import SwiftUI
import MapKit

struct ResearchView: View {
    @Environment(AppStore.self) private var store
    let tripID: UUID

    @State private var query = ""
    @State private var position: MapCameraPosition = .automatic

    struct Place: Identifiable {
        let id = UUID()
        let name: String
        let category: String
        let lat: Double
        let lon: Double
    }

    // test searches, replace with a search API later
    private let places = [
        Place(name: "Hotel del Coronado", category: "Hotel", lat: 32.6810, lon: -117.1783),
        Place(name: "Balboa Park", category: "Activity", lat: 32.7341, lon: -117.1449),
        Place(name: "USS Midway Museum", category: "Activity", lat: 32.7137, lon: -117.1751),
        Place(name: "Gaslamp Quarter", category: "Nightlife", lat: 32.7110, lon: -117.1600)
    ]

    private var filtered: [Place] {
        query.isEmpty ? places : places.filter { $0.name.localizedCaseInsensitiveContains(query) }
    }

    var body: some View {
        VStack(spacing: 0) {
            Map(position: $position) {
                ForEach(filtered) { p in
                    Marker(p.name, coordinate: CLLocationCoordinate2D(latitude: p.lat, longitude: p.lon))
                }
            }
            .frame(maxHeight: .infinity)

            VStack(spacing: 8) {
                TextField("Search hotels, activities...", text: $query)
                    .textFieldStyle(.roundedBorder)
                    .padding([.horizontal, .top])

                List(filtered) { p in
                    HStack {
                        VStack(alignment: .leading) {
                            Text(p.name).font(.headline)
                            Text(p.category).font(.caption).foregroundStyle(.secondary)
                        }
                        Spacer()
                        Button("Suggest") {
                            let s = Suggestion(title: p.name, category: p.category,
                                               author: store.currentUser,
                                               voters: [store.currentUser],
                                               latitude: p.lat, longitude: p.lon)
                            store.addSuggestion(tripID: tripID, s)
                        }
                        .buttonStyle(.borderedProminent)
                    }
                }
                .listStyle(.plain)
            }
            .frame(maxHeight: .infinity)
        }
        .navigationTitle("Research")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            if let t = store.trips.first(where: { $0.id == tripID }) {
                position = .region(MKCoordinateRegion(
                    center: CLLocationCoordinate2D(latitude: t.centerLat, longitude: t.centerLon),
                    span: MKCoordinateSpan(latitudeDelta: 0.2, longitudeDelta: 0.2)))
            }
        }
    }
}


#Preview {
    let store = AppStore()
    return NavigationStack {
        ResearchView(tripID: store.trips[0].id)
    }
    .environment(store)
}
