//
//  CompletedTasksView.swift
//  SmartTask
//
//  Created by Edouard Belhomme on 23/01/2026.
//

import SwiftData
import SwiftUI
import WidgetKit

/// A dedicated view for viewing and managing completed tasks.
/// Allows restoring tasks to the active list or permanently deleting them.
struct CompletedTasksView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    // Query all completed tasks, sorted by creation date (newest first)
    @Query(
        filter: #Predicate<TaskItem> { $0.isCompleted == true },
        sort: \TaskItem.createdAt,
        order: .reverse
    ) private var completedTasks: [TaskItem]

    var body: some View {
        ZStack {
            Color.clear.adaptiveBackground().ignoresSafeArea()

            if completedTasks.isEmpty {
                VStack(spacing: 16) {
                    Image(systemName: "archivebox")
                        .font(.system(size: 60))
                        .foregroundStyle(Color.secondary.opacity(0.3))
                        .padding()
                        .adaptiveBackground()
                        .clipShape(Circle())

                    Text(LocalizedStringKey("history_empty_title"))
                        .font(.system(.title2, design: .rounded).weight(.bold))
                        .foregroundStyle(Color.darkText)

                    Text(LocalizedStringKey("history_empty_desc"))
                        .font(.system(.body, design: .rounded))
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
            } else {
                List {
                    ForEach(completedTasks) { task in
                        TaskCard(task: task) {
                            restore(task)
                        }
                        .listRowInsets(EdgeInsets(top: 8, leading: 0, bottom: 8, trailing: 0))
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                            Button(role: .destructive) {
                                delete(task)
                            } label: {
                                Label("delete_button", systemImage: "trash")
                            }

                            Button {
                                restore(task)
                            } label: {
                                Label("restore_button", systemImage: "arrow.uturn.backward")
                            }
                            .tint(.blue)
                        }
                    }
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
            }
        }
        .navigationTitle(LocalizedStringKey("history_title"))
        .navigationBarTitleDisplayMode(.large)
    }

    private func restore(_ task: TaskItem) {
        withAnimation {
            task.isCompleted = false
            // Re-schedule reminders if needed (optional logic)
            if task.dueDate != nil && task.dueDate! > Date() {
                Task { await NotificationService.shared.scheduleReminders(for: task) }
            }
        }
        try? modelContext.save()
        WidgetCenter.shared.reloadAllTimelines()
    }

    private func delete(_ task: TaskItem) {
        withAnimation {
            modelContext.delete(task)
        }
        try? modelContext.save()
        WidgetCenter.shared.reloadAllTimelines()
    }
}

#Preview {
    NavigationStack {
        CompletedTasksView()
            .modelContainer(for: TaskItem.self, inMemory: true)
    }
}
