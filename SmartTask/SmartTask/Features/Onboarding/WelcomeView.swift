import SwiftUI
import SwiftData

struct WelcomeView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var profiles: [UserProfile]
    @State private var name: String = ""
    
    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            
            // Icon / Logo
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
            
            Text("Welcome to SmartTask")
                .font(.App.title)
                .foregroundStyle(Color.darkText)
            
            Text("Let's get to know each other.")
                .font(.App.body)
                .foregroundStyle(Color.softText)
            
            // Input Field
            TextField("Your Name", text: $name)
                .font(.App.title2)
                .multilineTextAlignment(.center)
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.cardBackground)
                )
                .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
                .padding(.horizontal, 32)
                .onChange(of: name) { _, newValue in
                    saveName(newValue)
                }
            
            Spacer()
            
            // Content spacer for floating button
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
            // Auto-saved by SwiftData
        }
    }
}

#Preview {
    WelcomeView()
        .modelContainer(for: UserProfile.self, inMemory: true)
}
