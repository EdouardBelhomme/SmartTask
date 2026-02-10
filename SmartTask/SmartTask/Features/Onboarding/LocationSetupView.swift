import SwiftUI
import CoreLocation

struct LocationSetupView: View {
    @Environment(LocationManager.self) private var locationManager
    @State private var showingAlert = false
    
    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            
            Image(systemName: "location.circle.fill")
                .font(.system(size: 60))
                .foregroundStyle(Color.Brand.primary)
                .padding()
                .background(
                    Circle()
                        .fill(.white.opacity(0.5))
                        .blur(radius: 5)
                )
                .shadow(color: Color.Brand.primary.opacity(0.2), radius: 10, x: 0, y: 5)
            
            Text("location_setup_title")
                .font(.App.title)
                .foregroundStyle(Color.darkText)
            
            Text("location_setup_desc")
                .font(.App.body)
                .foregroundStyle(Color.softText)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            Group {
                if locationManager.authorizationStatus == .denied {
                    VStack(spacing: 12) {
                        Text("location_setup_denied_title")
                            .font(.headline)
                            .foregroundStyle(.red)
                        
                        Text("location_setup_denied_desc")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                        
                        Button("location_setup_continue_manual") {
                            // Logic handled by OnboardingView via status change or manual next
                        }
                        .font(.caption.bold())
                        .foregroundStyle(.secondary)
                    }
                    .padding()
                    .background(Color.red.opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                } else {
                    Button(action: {
                        locationManager.requestPermission()
                    }) {
                        Text("location_setup_enable_button")
                            .font(.App.title2)
                            .foregroundStyle(Color.Brand.primary)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Color.cardBackground)
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                            .shadow(radius: 5)
                    }
                }
            }
            .padding(.horizontal, 32)
            
            Text("onboarding_privacy_note")
                .font(.caption)
                .foregroundStyle(Color.softText.opacity(0.8))
                .padding(.top)
            
            Spacer()
            
            // Content spacer for floating button
            Color.clear.frame(height: 100)
        }
    }
}

#Preview {
    LocationSetupView()
        .environment(LocationManager())
}
