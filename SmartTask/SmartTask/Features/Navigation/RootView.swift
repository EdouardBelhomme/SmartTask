//
//  RootView.swift
//  SmartTask
//

import SwiftData
import SwiftUI

struct RootView: View {
    @State private var selectedTab: NavigationTab = .tasks
    @State private var showingAddTask = false

    var body: some View {
        ZStack(alignment: .bottom) {
            Group {
                switch selectedTab {
                case .tasks:
                    TaskListView(showingAddTask: $showingAddTask)
                case .calendar:
                    CalendarMainView()
                }
            }
            .ignoresSafeArea(edges: .bottom)

            FloatingDock(selectedTab: $selectedTab, showingAddTask: $showingAddTask)
        }
        .sheet(isPresented: $showingAddTask) {
            AddTaskView()
        }
        .background(Color.clear.adaptiveBackground().ignoresSafeArea())
    }
}

#Preview {
    RootView()
        .environment(AppState.shared)
        .environment(AppContainer.shared)
}
