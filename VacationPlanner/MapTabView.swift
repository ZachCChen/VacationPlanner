import SwiftUI
import MapKit

struct TripMapView: View {
    @Environment(AppStore.self) private var store
    let tripID: UUID

    private var trip: Trip? {
        store.trips.first { $0.id == tripID }
    }

    var body: some View {
        if let trip {
            Map(initialPosition: .region(MKCoordinateRegion(
                center: CLLocationCoordinate2D(latitude: trip.centerLat, longitude: trip.centerLon),
                span: MKCoordinateSpan(latitudeDelta: 0.3, longitudeDelta: 0.3)))) {
                ForEach(trip.suggestions) { s in
                    if let c = s.coordinate {
                        Marker(s.title, systemImage: store.isConfirmed(s) ? "checkmark" : "questionmark",
                               coordinate: c)
                            .tint(store.isConfirmed(s) ? .green : .orange)
                    }
                }
            }
            .navigationTitle(trip.name)
            .navigationBarTitleDisplayMode(.inline)
        } else {
            ContentUnavailableView("Trip not found", systemImage: "map")
        }
    }
}

#Preview {
    let store = AppStore()
    return NavigationStack {
        TripMapView(tripID: store.trips[0].id)
    }
    .environment(store)
}
