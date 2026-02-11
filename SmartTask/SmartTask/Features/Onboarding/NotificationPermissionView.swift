import SwiftUI

struct NotificationPermissionView: View {
    var onAction: () -> Void = {}
    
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
            
            Text("notifications_title")
                .font(.App.title)
                .foregroundStyle(Color.darkText)
            
            Text("notifications_desc")
                .font(.App.body)
                .foregroundStyle(Color.softText)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            Button(action: {
                NotificationService.shared.requestPermission { _ in
                    Task { @MainActor in
                        onAction()
                    }
                }
            }) {
                Text("notifications_enable_button")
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
