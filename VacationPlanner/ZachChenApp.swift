import SwiftUI

@main
struct ZachChenApp: App {
    @State private var store = AppStore()

    var body: some Scene {
        WindowGroup {
            TripListView()
                .fullScreenCover(isPresented: Binding(
                    get: { !store.hasOnboarded },
                    set: { _ in }
                )) {
                    OnboardingView()
                }
                .environment(store)
        }
    }
}
