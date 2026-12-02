import SwiftUI

struct TripListView: View {
    @Environment(AppStore.self) private var store
    @State private var showAddTrip = false
    @State private var showSettings = false

    var body: some View {
        NavigationStack {
            List(store.trips) { trip in
                NavigationLink {
                    TripTabView(tripID: trip.id)
                } label: {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(trip.name).font(.headline)
                        Text(trip.destination).foregroundStyle(.secondary)
                        Text("\(trip.startDate.formatted(date: .abbreviated, time: .omitted)) – \(trip.endDate.formatted(date: .abbreviated, time: .omitted))")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Text("\(trip.members.count) people")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 4)
                }
            }
            .navigationTitle("My Trips")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button { showSettings = true } label: {
                        Image(systemName: "person.circle")
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showAddTrip = true } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showAddTrip) { AddTripView() }
            .sheet(isPresented: $showSettings) { SettingsView() }
        }
    }
}

struct AddTripView: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var destination = ""
    @State private var start = Date()
    @State private var end = Date().addingTimeInterval(60*60*24*3)
    @State private var inviteEmail = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Trip Details") {
                    TextField("Trip name", text: $name)
                    TextField("Destination", text: $destination)
                    DatePicker("Start", selection: $start, displayedComponents: .date)
                    DatePicker("End", selection: $end, in: start..., displayedComponents: .date)
                }
                Section("Invite Friends") {
                    TextField("Email address", text: $inviteEmail)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                }
            }
            .navigationTitle("New Trip")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Create") {
                        store.addTrip(name: name, destination: destination, start: start, end: end)
                        dismiss()
                    }
                    .disabled(name.isEmpty || destination.isEmpty)
                }
            }
        }
    }
}

#Preview("Trip List") {
    TripListView()
        .environment(AppStore())
}

#Preview("Add Trip") {
    AddTripView()
        .environment(AppStore())
}
