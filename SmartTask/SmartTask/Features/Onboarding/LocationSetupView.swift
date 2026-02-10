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
            
            Text("Enable Context Awareness")
                .font(.App.title)
                .foregroundStyle(Color.darkText)
            
            Text("SmartTask needs your location to switch lists automatically when you arrive at Work or Home.")
                .font(.App.body)
                .foregroundStyle(Color.softText)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            Group {
                if locationManager.authorizationStatus == .denied {
                    VStack(spacing: 12) {
                        Text("Location Access Denied")
                            .font(.headline)
                            .foregroundStyle(.red)
                        
                        Text("SmartContext features will be disabled. You can enable them later in Settings.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                        
                        Button("Continue manually") {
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
                        Text("Enable Location")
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
            
            Text("We respect your privacy. Location data never leaves your device.")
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
