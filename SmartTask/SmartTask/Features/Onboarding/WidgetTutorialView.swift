import SwiftUI

struct WidgetTutorialView: View {
    
    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            
            // Widget Placeholder Graphic
            RoundedRectangle(cornerRadius: 24)
                .fill(.white.opacity(0.2))
                .frame(width: 160, height: 160)
                .overlay(
                    VStack(spacing: 12) {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(.white.opacity(0.4))
                            .frame(height: 20)
                            .padding(.horizontal)
                        
                        RoundedRectangle(cornerRadius: 8)
                            .fill(.white.opacity(0.3))
                            .frame(height: 12)
                            .padding(.horizontal)
                        
                        RoundedRectangle(cornerRadius: 8)
                            .fill(.white.opacity(0.3))
                            .frame(height: 12)
                            .padding(.horizontal)
                    }
                )
                .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
                .rotationEffect(.degrees(-5))
            
            Text("Stay in Context")
                .font(.App.title)
                .foregroundStyle(Color.darkText)
            
            Text("Add the SmartTask widget to your Home Screen to see your tasks change automatically as you move.")
                .font(.App.body)
                .foregroundStyle(Color.softText)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            Spacer()
            
            // Content spacer for floating button
            Color.clear.frame(height: 100)
        }
    }
}

#Preview {
    WidgetTutorialView()
}
