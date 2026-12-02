import SwiftUI

struct OnboardingView: View {
    @Environment(AppStore.self) private var store

    private let options = [
        "Beach", "Hiking", "Nightlife", "Food", "Museums",
        "Theme parks", "Road trips", "Budget-friendly", "Luxury", "Relaxing"
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Welcome!")
                .font(.largeTitle.bold())
            Text("What kind of trips do you like? Pick as many as you want.")
                .foregroundStyle(.secondary)

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 120))], spacing: 12) {
                ForEach(options, id: \.self) { option in
                    let selected = store.preferences.contains(option)
                    Button {
                        if selected { store.preferences.remove(option) }
                        else { store.preferences.insert(option) }
                    } label: {
                        Text(option)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(selected ? Color.accentColor : Color(.secondarySystemBackground))
                            .foregroundStyle(selected ? .white : .primary)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                }
            }

            Spacer()

            Button {
                store.hasOnboarded = true
            } label: {
                Text("Continue")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.accentColor)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
        .padding()
    }
}


#Preview {
    OnboardingView()
        .environment(AppStore())
}
