//
//  ContentView.swift
//  SmartTask
//
//  Created by Edouard Belhomme on 22/01/2026.
//

import SwiftData
import SwiftUI

struct ContentView: View {

    var body: some View {
        NavigationStack {
            RootView()
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: TaskItem.self, inMemory: true)
}
