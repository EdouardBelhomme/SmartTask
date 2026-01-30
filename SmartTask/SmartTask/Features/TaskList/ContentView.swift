//
//  ContentView.swift
//  SmartTask
//
//  Created by Edouard Belhomme on 22/01/2026.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    // ContentView est maintenant un simple wrapper.
    // Toute la logique d'état et de vue principale est dans TaskListView.
    
    var body: some View {
        NavigationStack {
            TaskListView()
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: TaskItem.self, inMemory: true)
}
