import SwiftUI

struct NotificationPermissionView: View {
    
    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            
            Image(systemName: "bell.badge.fill")
                .font(.system(size: 60))
                .foregroundStyle(Color.Brand.secondary)
                .padding()
                .background(
                    Circle()
                        .fill(.white.opacity(0.5))
                        .blur(radius: 5)
                )
                .shadow(color: Color.Brand.secondary.opacity(0.2), radius: 10, x: 0, y: 5)
            
            Text("Stay Updated")
                .font(.App.title)
                .foregroundStyle(Color.darkText)
            
            Text("Receive notifications when you enter your work or home zone.")
                .font(.App.body)
                .foregroundStyle(Color.softText)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            Button(action: {
                NotificationService.shared.requestPermission()
            }) {
                Text("Enable Notifications")
                    .font(.App.title2)
                    .foregroundStyle(Color.Brand.secondary)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .shadow(radius: 5)
            }
            .padding(.horizontal, 32)
            
            Spacer()
            
            // Content spacer for floating button
            Color.clear.frame(height: 100)
        }
    }
}
