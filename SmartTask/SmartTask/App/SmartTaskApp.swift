//
//  SmartTaskApp.swift
//  SmartTask
//
//  Created by Edouard Belhomme on 22/01/2026.
//

import SwiftUI
import SwiftData
import CoreLocation
import AppIntents

struct SmartTaskIntentsPackage: AppIntentsPackage {
    static var intentClasses: [any AppIntent.Type] {
        [AddTaskIntent.self, SmartTaskFocusFilter.self, CompleteTaskIntent.self]
    }
}

@main
struct SmartTaskApp: App {
    @State private var appState = AppState.shared
    @State private var appContainer = AppContainer.shared
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding: Bool = false
    @AppStorage("selectedTheme", store: UserDefaults(suiteName: "group.com.belhomme.SmartTask")) private var selectedTheme: String = AppTheme.terracotta.rawValue

    init() {
        if ProcessInfo.processInfo.arguments.contains("--reset-onboarding") {
            UserDefaults.standard.set(false, forKey: "hasCompletedOnboarding")
        }
    }

    static var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            TaskItem.self,
            UserProfile.self,
        ])
        
        // Tentative de récupération de l'URL de l'App Group
        let groupURL = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: "group.com.belhomme.SmartTask")
        
        // Fallback sur le dossier documents local si l'App Group n'est pas dispo
        let storeURL = groupURL?.appendingPathComponent("SmartTask.sqlite") 
            ?? FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].appendingPathComponent("SmartTask.sqlite")
            
        let modelConfiguration = ModelConfiguration("SmartTask", schema: schema, url: storeURL)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            print("ModelContainer error: \(error)")
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            Group {
                if hasCompletedOnboarding {
                    ContentView()
                } else {
                    OnboardingView()
                }
            }
            .id(selectedTheme) // ⚡️ Forces full re-render on theme change
            .environment(appState)
            .environment(appContainer)
            .environment(appContainer.locationManager)
        }
        .modelContainer(SmartTaskApp.sharedModelContainer)
    }
}
