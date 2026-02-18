import SwiftData
import SwiftUI

struct WelcomeView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var profiles: [UserProfile]
    @State private var name: String = ""

    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: "sparkles")
                .font(.system(size: 60))
                .foregroundStyle(Color.Brand.primary)
                .padding()
                .background(
                    Circle()
                        .fill(.white.opacity(0.5))
                        .blur(radius: 5)
                )
                .shadow(color: Color.Brand.primary.opacity(0.2), radius: 10, x: 0, y: 5)

            Text("welcome_title")
                .font(.App.title)
                .foregroundStyle(Color.darkText)
                .accessibilityIdentifier("welcomeTitle")

            Text("welcome_subtitle")
                .font(.App.body)
                .foregroundStyle(Color.softText)

            TextField("welcome_name_placeholder", text: $name)
                .font(.App.title2)
                .multilineTextAlignment(.center)
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.cardBackground)
                )
                .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
                .padding(.horizontal, 32)
                .accessibilityIdentifier("onboardingNameField")
                .onChange(of: name) { _, newValue in
                    saveName(newValue)
                }

            Spacer()

            Color.clear.frame(height: 100)
        }
        .onAppear {
            if let profile = profiles.first {
                name = profile.name
            } else {
                let newProfile = UserProfile(name: "")
                modelContext.insert(newProfile)
            }
        }
    }

    private func saveName(_ newName: String) {
        if let profile = profiles.first {
            profile.name = newName

        }
    }
}

#Preview {
    WelcomeView()
        .modelContainer(for: UserProfile.self, inMemory: true)
}
