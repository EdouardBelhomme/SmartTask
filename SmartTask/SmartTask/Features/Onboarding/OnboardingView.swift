import CoreLocation
import SwiftData
import SwiftUI

/// Root view for the Onboarding flow.
/// Orchestrates the page transitions (Welcome -> Location -> Notifications -> Widget).
struct OnboardingView: View {
    @State private var currentPage = 0
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding: Bool = false
    @Query private var profiles: [UserProfile]
    @State private var showingNameAlert = false
    @Environment(LocationManager.self) private var locationManager

    var body: some View {
        ZStack {

            Color.clear.adaptiveBackground().ignoresSafeArea()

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

            VStack {
                Spacer()
                Button(action: {

                    UIApplication.shared.sendAction(
                        #selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)

                    if currentPage == 0 {
                        if let profile = profiles.first,
                            !profile.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                        {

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
                .accessibilityIdentifier("onboardingNextButton")
                .padding(.horizontal, 32)
                .padding(.bottom, 50)
            }
        }
        .contentShape(Rectangle())
        .highPriorityGesture(
            DragGesture()
                .onEnded { value in
                    if value.translation.width > 50 && currentPage > 0 {

                        withAnimation {
                            currentPage -= 1
                        }
                    }
                }
        )
        .alert("onboarding_name_required_title", isPresented: $showingNameAlert) {
            Button("OK", role: .cancel) {}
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

                    withAnimation {
                        currentPage = 3
                    }
                }
            }
        }
    }
}

#Preview {
    OnboardingView()
}
