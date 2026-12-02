import Foundation
import MapKit

struct Suggestion: Identifiable {
    var id = UUID()
    var title: String
    var category: String
    var author: String
    var voters: Set<String> = []
    var latitude: Double? = nil
    var longitude: Double? = nil

    var coordinate: CLLocationCoordinate2D? {
        guard let latitude, let longitude else { return nil }
        return CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}

struct ChatMessage: Identifiable {
    var id = UUID()
    var sender: String
    var text: String
    var replyingTo: String? = nil
}

struct Trip: Identifiable {
    var id = UUID()
    var name: String
    var destination: String
    var startDate: Date
    var endDate: Date
    var members: [String]
    var suggestions: [Suggestion] = []
    var messages: [ChatMessage] = []
    var centerLat: Double
    var centerLon: Double
}

@Observable
class AppStore {
    let currentUser = "You"

    let voteThreshold = 2 // TODO: Find better voting logic later
    
    var hasOnboarded = false
    var preferences: Set<String> = []
    var lastTripID: UUID? = nil
    var trips: [Trip] = AppStore.sampleTrips()

    func index(of tripID: UUID) -> Int? {
        trips.firstIndex { $0.id == tripID }
    }

    func isConfirmed(_ s: Suggestion) -> Bool {
        s.voters.count >= voteThreshold
    }

    func toggleVote(tripID: UUID, suggestionID: UUID) {
        guard let t = index(of: tripID),
              let s = trips[t].suggestions.firstIndex(where: { $0.id == suggestionID }) else { return }
        if trips[t].suggestions[s].voters.contains(currentUser) {
            trips[t].suggestions[s].voters.remove(currentUser)
        } else {
            trips[t].suggestions[s].voters.insert(currentUser)
        }
    }

    func addSuggestion(tripID: UUID, _ suggestion: Suggestion) {
        guard let t = index(of: tripID) else { return }
        trips[t].suggestions.append(suggestion)
    }

    func send(tripID: UUID, text: String, replyingTo: String? = nil) {
        guard let t = index(of: tripID), !text.isEmpty else { return }
        trips[t].messages.append(ChatMessage(sender: currentUser, text: text, replyingTo: replyingTo))
    }

    func addTrip(name: String, destination: String, start: Date, end: Date) {
        let trip = Trip(name: name, destination: destination, startDate: start, endDate: end,
                        members: [currentUser], centerLat: 37.7749, centerLon: -122.4194)
        trips.append(trip)
    }

    static func sampleTrips() -> [Trip] {
        var trip = Trip(
            name: "Spring Break 2027",
            destination: "San Diego, CA",
            startDate: Date().addingTimeInterval(60*60*24*120),
            endDate: Date().addingTimeInterval(60*60*24*126),
            members: ["You", "Alex", "Jordan", "Sam"],
            centerLat: 32.7157, centerLon: -117.1611
        )
        trip.suggestions = [
            Suggestion(title: "Beachfront Airbnb", category: "Hotel", author: "Alex",
                       voters: ["Alex", "Jordan", "Sam"], latitude: 32.7970, longitude: -117.2540),
            Suggestion(title: "San Diego Zoo", category: "Activity", author: "Jordan",
                       voters: ["Jordan"], latitude: 32.7353, longitude: -117.1490),
            Suggestion(title: "Tacos at Barrio Logan", category: "Food", author: "Sam",
                       voters: ["Sam", "Alex"], latitude: 32.7033, longitude: -117.1400),
            Suggestion(title: "Sunset Cliffs hike", category: "Activity", author: "Alex",
                       voters: [], latitude: 32.7200, longitude: -117.2540)
        ]
        trip.messages = [
            ChatMessage(sender: "Alex", text: "airbnb?"),
            ChatMessage(sender: "Jordan", text: "i want zoo", replyingTo: "San Diego Zoo"),
            ChatMessage(sender: "You", text: "i will vote now")
        ]
        return [trip]
    }
}
