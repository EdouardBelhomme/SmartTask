//
//  CategoryStyle.swift
//  SmartTask
//
//  Created by Edouard Belhomme on 22/01/2026.
//

import SwiftUI

extension String {
    var categoryColor: Color {
        switch self {
        case "Work": return Color.Brand.work
        case "Personal": return Color.Brand.personal
        case "Shopping": return Color.Brand.shopping
        case "Health": return Color.Brand.health
        default: return Color.gray
        }
    }
    
    var categoryIcon: String {
        switch self {
        case "Work": return "briefcase.fill"
        case "Personal": return "person.fill"
        case "Shopping": return "cart.fill"
        case "Health": return "heart.fill"
        default: return "tag.fill"
        }
    }
    
    var categoryLabel: String {
        switch self {
        case "Work": return NSLocalizedString("category_work", comment: "Work category")
        case "Personal": return NSLocalizedString("category_personal", comment: "Personal category")
        case "Shopping": return NSLocalizedString("category_shopping", comment: "Shopping category")
        case "Health": return NSLocalizedString("category_health", comment: "Health category")
        default: return self
        }
    }
}
