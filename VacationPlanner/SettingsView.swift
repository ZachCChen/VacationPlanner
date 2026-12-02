import SwiftUI

struct SettingsView: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section("Account") {
                    LabeledContent("Name", value: store.currentUser)
                    LabeledContent("Email", value: "you@example.com")
                }
                Section("Preferences") {
                    if store.preferences.isEmpty {
                        Text("None selected").foregroundStyle(.secondary)
                    } else {
                        Text(store.preferences.sorted().joined(separator: ", "))
                    }
                    Button("Redo preference questions") { store.hasOnboarded = false }
                }
                Section("Privacy") {
                    Toggle("Share my location", isOn: .constant(true))
                }
                Section {
                    Button("Sign Out", role: .destructive) { }
                }
            }
            .navigationTitle("Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}


#Preview {
    SettingsView()
        .environment(AppStore())
}
