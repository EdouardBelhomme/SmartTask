//
//  SmartTaskApp.swift
//  SmartTask
//
//  Created by Edouard Belhomme on 22/01/2026.
//

import AppIntents
import CoreLocation
import SwiftData
import SwiftUI

struct SmartTaskIntentsPackage: AppIntentsPackage {
    static var intentClasses: [any AppIntent.Type] {
        [AddTaskIntent.self, SmartTaskFocusFilter.self, CompleteTaskIntent.self]
    }
}

@main
/// The application entry point.
/// Configures the SwiftData ModelContainer, AppState, and WindowGroup.
struct SmartTaskApp: App {
    @State private var appState = AppState.shared
    @State private var appContainer = AppContainer.shared
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding: Bool = false
    @AppStorage("selectedTheme", store: UserDefaults(suiteName: "group.com.belhomme.SmartTask"))
    private var selectedTheme: String = AppTheme.terracotta.rawValue

    init() {
        if ProcessInfo.processInfo.arguments.contains("--reset-onboarding") {
            UserDefaults.standard.set(false, forKey: "hasCompletedOnboarding")
        }
        if ProcessInfo.processInfo.arguments.contains("--skip-onboarding") {
            UserDefaults.standard.set(true, forKey: "hasCompletedOnboarding")
        }
    }

        }
    }()

    /// Shared SwiftData container configuration.
    /// Sets up the SQLite store in the App Group container to allow Widget access.
    static var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            TaskItem.self,
            UserProfile.self,
        ])

        let groupURL = FileManager.default.containerURL(
            forSecurityApplicationGroupIdentifier: "group.com.belhomme.SmartTask")

        let storeURL =
            groupURL?.appendingPathComponent("SmartTask.sqlite")
            ?? FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("SmartTask.sqlite")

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
            .id(selectedTheme)
            .environment(appState)
            .environment(appContainer)
            .environment(appContainer.locationManager)
        }
        .modelContainer(SmartTaskApp.sharedModelContainer)
    }
}
