//
//  CategoryStyle.swift
//  SmartTask
//
//  Created by Edouard Belhomme on 22/01/2026.
//

import SwiftUI

extension String {
    var categoryColor: Color {
        switch self.lowercased() {
        case "work": return Color.Brand.work
        case "personal": return Color.Brand.personal
        case "shopping": return Color.Brand.shopping
        case "health": return Color.Brand.health
        default: return Color.gray
        }
    }
    
    var categoryIcon: String {
        switch self.lowercased() {
        case "work": return "briefcase.fill"
        case "personal": return "person.fill"
        case "shopping": return "cart.fill"
        case "health": return "heart.fill"
        default: return "tag.fill"
        }
    }
    
    // Returns the translation key for SwiftUI to handle
    var categoryLabel: String {
        switch self.lowercased() {
        case "work": return "category_work"
        case "personal": return "category_personal"
        case "shopping": return "category_shopping"
        case "health": return "category_health"
        default: return self
        }
    }
}