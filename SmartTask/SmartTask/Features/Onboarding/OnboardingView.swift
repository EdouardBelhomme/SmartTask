import SwiftUI
import SwiftData
import CoreLocation

struct OnboardingView: View {
    @State private var currentPage = 0
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding: Bool = false
    @Query private var profiles: [UserProfile]
    @State private var showingNameAlert = false
    @Environment(LocationManager.self) private var locationManager
    
    var body: some View {
        ZStack {
            // Simple Background
            Color.clear.adaptiveBackground().ignoresSafeArea()
            
            // Content
            Group {
                switch currentPage {
                case 0:
                    WelcomeView()
                        .transition(.move(edge: .trailing))
                case 1:
                    LocationSetupView()
                        .transition(.move(edge: .trailing))
                case 2:
                    LocationDefinitionView()
                        .transition(.move(edge: .trailing))
                case 3:
                    NotificationPermissionView(onAction: {
                        withAnimation {
                            currentPage += 1
                        }
                    })
                        .transition(.move(edge: .trailing))
                case 4:
                    WidgetTutorialView()
                        .transition(.move(edge: .trailing))
                default:
                    EmptyView()
                }
            }
            .animation(.easeInOut, value: currentPage)
            
            // Persistent Navigation Button
            VStack {
                Spacer()
                Button(action: {
                    // Dismiss keyboard if open
                    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                    
                    // Name Validation
                    if currentPage == 0 {
                        if let profile = profiles.first, !profile.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                            // Valid
                        } else {
                            showingNameAlert = true
                            return
                        }
                    }
                    
                    withAnimation {
                        if currentPage < 4 {
                            currentPage += 1
                        } else {
                            hasCompletedOnboarding = true
                        }
                    }
                }) {
                    Text(currentPage < 4 ? "onboarding_next" : "onboarding_get_started")
                }
                .buttonStyle(PrimaryButtonStyle())
                .padding(.horizontal, 32)
                .padding(.bottom, 50)
            }
        }
        .contentShape(Rectangle()) // Ensure the entire area is tappable/swipeable
        .highPriorityGesture(
            DragGesture()
                .onEnded { value in
                    if value.translation.width > 50 && currentPage > 0 {
                        // Swipe Right (Back)
                        withAnimation {
                            currentPage -= 1
                        }
                    }
                }
        )
        .alert("onboarding_name_required_title", isPresented: $showingNameAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("onboarding_name_required_message")
        }
        .onChange(of: locationManager.authorizationStatus) { _, status in
            if currentPage == 1 {
                if status == .authorizedAlways || status == .authorizedWhenInUse {
                    withAnimation {
                        currentPage += 1
                    }
                } else if status == .denied || status == .restricted {
                    // Skip location configuration if denied
                    withAnimation {
                        currentPage = 3 // Skip to Notification Permission (index 3)
                    }
                }
            }
        }
    }
}

#Preview {
    OnboardingView()
}