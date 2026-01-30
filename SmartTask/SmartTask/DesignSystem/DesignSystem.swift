//
//  DesignSystem.swift
//  SmartTask
//
//  Created by Edouard Belhomme on 27/01/2026.
//

import SwiftUI

// --- EXTENSION HEX ---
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

// --- PALETTE "TERRACOTTA & SAGE" ---
extension Color {
    // Background principal - Crème chaud
    static let offWhite = Color(hex: "F6F3EE")
    
    // Texte principal - Gris chaud
    static let darkText = Color(hex: "3D405B")
    // Texte secondaire - Gris doux (pour les sous-titres)
    static let softText = Color(hex: "7A7A7A")
    
    struct Brand {
        // Couleurs de catégories vibrantes mais douces
        static let work = Color(hex: "3D405B") // Reprise du gris chaud pour le travail (pro)
        static let personal = Color(hex: "E07A5F") // Terracotta pour le perso (chaleur)
        static let shopping = Color(hex: "F2CC8F") // Jaune moutarde doux pour les courses
        static let health = Color(hex: "81B29A") // Vert sauge pour la santé
        
        // La couleur "Signature" : Terracotta moderne
        static let primary = Color(hex: "E07A5F")
        // Accent secondaire : Vert sauge
        static let secondary = Color(hex: "81B29A")
    }
    
    struct Gradients {
        // Dégradé Terracotta doux
        static let primary = LinearGradient(
            colors: [Color(hex: "E07A5F"), Color(hex: "E6967A")],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

// --- EXTENSIONS UTILES ---
extension View {
    func cardStyle() -> some View {
        self
            .padding()
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            .shadow(color: Color.Brand.primary.opacity(0.08), radius: 15, x: 0, y: 6) // Ombre teintée terracotta très légère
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
