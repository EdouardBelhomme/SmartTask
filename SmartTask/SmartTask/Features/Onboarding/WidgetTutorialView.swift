import SwiftUI

struct WidgetTutorialView: View {
    
    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            
            // Widget Placeholder Graphic
            RoundedRectangle(cornerRadius: 24)
                .fill(Color.cardBackground)
                .frame(width: 160, height: 160)
                .overlay(
                    VStack(spacing: 12) {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color.Brand.primary.opacity(0.2))
                            .frame(height: 20)
                            .padding(.horizontal)
                        
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color.secondary.opacity(0.1))
                            .frame(height: 12)
                            .padding(.horizontal)
                        
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color.secondary.opacity(0.1))
                            .frame(height: 12)
                            .padding(.horizontal)
                    }
                )
                .shadow(color: .black.opacity(0.15), radius: 15, x: 0, y: 8)
                .rotationEffect(.degrees(-5))
            
            Text("widget_tutorial_title")
                .font(.App.title)
                .foregroundStyle(Color.darkText)
            
            Text("widget_tutorial_desc")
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
