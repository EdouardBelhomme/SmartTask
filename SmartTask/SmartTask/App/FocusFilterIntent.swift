//
//  FocusFilterIntent.swift
//  SmartTask
//
//  Created by Edouard Belhomme on 28/01/2026.
//

import AppIntents
import SwiftUI

struct SmartTaskFocusFilter: SetFocusFilterIntent {
    static let title: LocalizedStringResource = "Set SmartTask Context"
    static let description: LocalizedStringResource = "Switch SmartTask filter based on current Focus mode."
    
    @Parameter(title: "Context")
    var context: String?
    
    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: "\(context ?? "All")")
    }
    
    static var parameterSummary: some ParameterSummary {
        Summary("Filter by \(\.$context)")
    }
    
    func perform() async throws -> some IntentResult {
        if let context = context {
            await MainActor.run {
                AppState.shared.currentContext = context
            }
            
            let defaults = UserDefaults(suiteName: "group.com.belhomme.SmartTask")
            defaults?.set(context, forKey: "currentContext")
        }
        return .result()
    }
}
