//
//  DesignSystem.swift
//  SmartTask
//
//  Created by Edouard Belhomme on 27/01/2026.
//

import SwiftUI
import UIKit

// --- EXTENSIONS HEX ROBUSTES ---
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// --- COULEURS STATIQUES POUR LE RENDU ---
// Ces couleurs servent de base pour les modificateurs adaptatifs
extension Color {
    static let lightOffWhite = Color(hex: "F6F3EE")
    static let darkOffWhite = Color.black
    
    static let lightCard = Color.white
    static let darkCard = Color(hex: "1C1C1E")
}

// --- PALETTE PUBLIQUE (API) ---
// Ces propriétés sont utilisées dans les vues. On utilise UIColor ici de manière
// simple (sans provider dynamique complexe) ou des couleurs système pour éviter le crash.
extension Color {
    // Texte principal
    static var darkText: Color {
        return Color.primary
    }
    
    // Texte secondaire (Gris doux)
    static var softText: Color {
        return Color.secondary
    }
    
    // Background principal (Fallback si le modifier n'est pas utilisé)
    static var offWhite: Color {
        return Color(UIColor.systemGroupedBackground)
    }
    
    // Background des cartes (Fallback)
    static var cardBackground: Color {
        return Color(UIColor.secondarySystemGroupedBackground)
    }
    
    struct Brand {
        static var work: Color { AppTheme.current.work }
        static var personal: Color { AppTheme.current.personal }
        static var shopping: Color { AppTheme.current.shopping }
        static var health: Color { AppTheme.current.health }
        
        static var primary: Color { AppTheme.current.primary }
        static var secondary: Color { AppTheme.current.secondary }
    }
    
    struct Gradients {
        static var primary: LinearGradient {
            LinearGradient(
                colors: [Color.Brand.primary, Color.Brand.primary.opacity(0.8)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }
}

// --- TYPOGRAPHY ---
extension Font {
    struct App {
        static let title = Font.system(.title, design: .rounded).weight(.bold)
        static let title2 = Font.system(.title2, design: .rounded).weight(.semibold)
        static let title3 = Font.system(.title3, design: .rounded).weight(.semibold)
        static let body = Font.system(.body, design: .rounded)
    }
}

// --- MODIFICATEURS ADAPTATIFS (THREAD-SAFE) ---
struct AdaptiveBackground: ViewModifier {
    @Environment(\.colorScheme) var colorScheme
    
    func body(content: Content) -> some View {
        content
            .background(colorScheme == .dark ? AppTheme.current.darkBackground : AppTheme.current.lightBackground)
    }
}

struct AdaptiveCardBackground: ViewModifier {
    @Environment(\.colorScheme) var colorScheme
    let cornerRadius: CGFloat
    
    func body(content: Content) -> some View {
        content
            .background(colorScheme == .dark ? Color.darkCard : Color.lightCard)
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 5)
    }
}

extension View {
    func adaptiveBackground() -> some View {
        self.modifier(AdaptiveBackground())
    }
    
    func cardStyle() -> some View {
        self.modifier(AdaptiveCardBackground(cornerRadius: 24))
    }
    
    func titleStyle() -> some View {
        self
            .font(.system(.title2, design: .rounded).weight(.heavy))
            .foregroundStyle(Color.darkText)
    }
}

// --- BOUTONS ---
struct PrimaryButtonStyle: ButtonStyle {
    var color: Color = Color.Brand.primary
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(.headline, design: .rounded).weight(.bold))
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding()
            .background(color)
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .animation(.spring(response: 0.3), value: configuration.isPressed)
            .shadow(color: color.opacity(0.3), radius: 8, x: 0, y: 4)
    }
}