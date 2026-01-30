//
//  Localization+Extensions.swift
//  SmartTask
//
//  Created by BMad Agent on 28/01/2026.
//

import Foundation

extension String {
    /// Returns the localized version of the string using the main bundle.
    var localized: String {
        // Force the use of the main bundle to find translations, 
        // which works better for extensions like Widgets.
        return NSLocalizedString(self, bundle: .main, comment: "")
    }
}