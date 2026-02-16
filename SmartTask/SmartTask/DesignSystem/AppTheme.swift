//
//  AppTheme.swift
//  SmartTask
//
//  Created by Edouard Belhomme on 11/02/2026.
//

import SwiftUI

/// Defines the color themes available in the app.
/// Raw value is used for UserDefaults storage.
enum AppTheme: String, CaseIterable, Identifiable {
    case terracotta  // Default (current)
    case ocean
    case sunset
    case forest
    
    var id: String { rawValue }
    
    /// Main brand color used for buttons, links, toggles, etc.
    var primary: Color {
        switch self {
        case .terracotta: return Color(hex: "E07A5F")
        case .ocean:      return Color(hex: "2A6CB5")
        case .sunset:     return Color(hex: "E76F51") // Adjusted for better contrast
        case .forest:     return Color(hex: "2D6A4F")
        }
    }
    
    /// Complementary secondary color (less vibrant)
    var secondary: Color {
        switch self {
        case .terracotta: return Color(hex: "81B29A")
        case .ocean:      return Color(hex: "5BA4CF")
        case .sunset:     return Color(hex: "E9C46A") // Warm Gold
        case .forest:     return Color(hex: "52B788")
        }
    }
    
    // MARK: - Category Colors
    
    /// Color for 'Work' category (Usually Dark/Neutral)
    var work: Color {
        switch self {
        case .terracotta: return Color(hex: "3D405B")
        case .ocean:      return Color(hex: "1D3557") // Navy
        case .sunset:     return Color(hex: "264653") // Dark Teal
        case .forest:     return Color(hex: "1B4332") // Dark Green
        }
    }
    
    /// Color for 'Shopping' category (Usually Light/Accent)
    var shopping: Color {
        switch self {
        case .terracotta: return Color(hex: "F2CC8F")
        case .ocean:      return Color(hex: "A8DADC") // Cyan/Ice
        case .sunset:     return Color(hex: "F4A261") // Peach
        case .forest:     return Color(hex: "D8F3DC") // Mint
        }
    }
    
    // MARK: - Background Colors
    
    var lightBackground: Color {
        switch self {
        case .terracotta: return Color(hex: "F6F3EE") // Warm off-white
        case .ocean:      return Color(hex: "F0F8FF") // Alice Blue
        case .sunset:     return Color(hex: "FFF5F2") // Very light peach
        case .forest:     return Color(hex: "F2F7F4") // Mint cream
        }
    }
    
    var darkBackground: Color {
        switch self {
        case .terracotta: return Color.black
        case .ocean:      return Color(hex: "05101A") // Deep Navy
        case .sunset:     return Color(hex: "1F100B") // Deep Brown
        case .forest:     return Color(hex: "09140E") // Deep Green
        }
    }
    
    /// Alias for Secondary/Health
    var health: Color { secondary }
    
    /// Alias for Primary/Personal
    var personal: Color { primary }
    
    /// Localized name for Settings UI
    var localizedName: LocalizedStringKey {
        switch self {
        case .terracotta: return "theme_terracotta"
        case .ocean:      return "theme_ocean"
        case .sunset:     return "theme_sunset"
        case .forest:     return "theme_forest"
        }
    }
    
    /// Reads the currently selected theme from UserDefaults (Single Source of Truth)
    /// Reads the currently selected theme from UserDefaults (Single Source of Truth)
    static var current: AppTheme {
        let store = UserDefaults(suiteName: "group.com.belhomme.SmartTask")
        let rawValue = store?.string(forKey: "selectedTheme") ?? ""
        return AppTheme(rawValue: rawValue) ?? .terracotta
    }
}
