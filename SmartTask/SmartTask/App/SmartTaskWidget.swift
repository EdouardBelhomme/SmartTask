//
//  SmartTaskWidget.swift
//  SmartTask
//
//  Created by BMad Agent on 28/01/2026.
//

import WidgetKit
import SwiftUI
import SwiftData
import AppIntents

// 1. Intent interactif pour cocher une tâche depuis le widget
struct CompleteTaskIntent: AppIntent {
    static let title: LocalizedStringResource = "complete_task_intent"
    
    @Parameter(title: "ID")
    var taskId: String
    
    init() { self.taskId = "" }
    init(taskId: UUID) { self.taskId = taskId.uuidString }
    
    @MainActor
    func perform() async throws -> some IntentResult {
        guard let groupURL = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: "group.com.belhomme.SmartTask") else {
            return .result()
        }
        
        let storeURL = groupURL.appendingPathComponent("SmartTask.sqlite")
        let container = try ModelContainer(for: TaskItem.self, configurations: ModelConfiguration(url: storeURL))
        
        let fetchDescriptor = FetchDescriptor<TaskItem>()
        let tasks = try container.mainContext.fetch(fetchDescriptor)
        
        if let taskToComplete = tasks.first(where: { $0.id.uuidString == taskId }) {
            taskToComplete.isCompleted = true
            try container.mainContext.save()
            WidgetCenter.shared.reloadAllTimelines()
        }
        
        return .result()
    }
}

// 2. Fournisseur de données pour le widget
@MainActor
struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> SimpleEntry {
        SimpleEntry(date: Date(), tasks: [])
    }

    func getSnapshot(in context: Context, completion: @escaping (SimpleEntry) -> ()) {
        completion(SimpleEntry(date: Date(), tasks: []))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<SimpleEntry>) -> ()) {
        let tasks = fetchTasks()
        let entry = SimpleEntry(date: Date(), tasks: tasks)
        let timeline = Timeline(entries: [entry], policy: .atEnd)
        completion(timeline)
    }
    
    private func fetchTasks() -> [SimpleTask] {
        guard let groupURL = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: "group.com.belhomme.SmartTask") else {
            return []
        }
        
        do {
            let storeURL = groupURL.appendingPathComponent("SmartTask.sqlite")
            let container = try ModelContainer(for: TaskItem.self, configurations: ModelConfiguration(url: storeURL))
            
            let contextName = UserDefaults(suiteName: "group.com.belhomme.SmartTask")?.string(forKey: "currentContext") ?? "All"
            
            let descriptor = FetchDescriptor<TaskItem>(
                predicate: #Predicate<TaskItem> { !$0.isCompleted },
                sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
            )
            
            let allTasks = try container.mainContext.fetch(descriptor)
            
            let filtered = contextName == "All" 
                ? allTasks 
                : allTasks.filter { $0.category == contextName }
                
            return filtered.map { SimpleTask(id: $0.id, title: $0.title) }
        } catch {
            return []
        }
    }
}

// Simple struct to hold data without keeping SwiftData references alive
struct SimpleTask: Identifiable {
    let id: UUID
    let title: String
}

struct SimpleEntry: TimelineEntry {
    let date: Date
    let tasks: [SimpleTask]
}

// 3. Interface visuelle du widget
struct SmartTaskWidgetEntryView : View {
    var entry: Provider.Entry

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header fixe en haut
            HStack {
                Image(systemName: "sparkles")
                    .foregroundStyle(Color.Brand.primary)
                    .font(.system(size: 14, weight: .bold))
                Text("SmartTask")
                    .font(.system(.caption, design: .rounded).weight(.black))
                    .foregroundStyle(Color.Brand.primary)
                Spacer()
            }
            .padding(.bottom, 12)
            
            if entry.tasks.isEmpty {
                Spacer()
                Text(LocalizedStringKey("widget_empty_state"))
                    .font(.system(.footnote, design: .rounded).weight(.medium))
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                Spacer()
            } else {
                VStack(alignment: .leading, spacing: 10) {
                    ForEach(entry.tasks.prefix(3)) { task in
                        HStack(spacing: 8) {
                            Button(intent: CompleteTaskIntent(taskId: task.id)) {
                                ZStack {
                                    Circle()
                                        .stroke(Color.Brand.primary.opacity(0.5), lineWidth: 2)
                                        .frame(width: 22, height: 22)
                                    Circle()
                                        .fill(Color.Brand.primary.opacity(0.1))
                                        .frame(width: 14, height: 14)
                                }
                            }
                            .buttonStyle(.plain)
                            
                            Text(task.title)
                                .font(.system(.footnote, design: .rounded).weight(.semibold))
                                .lineLimit(1)
                                .foregroundStyle(Color.darkText)
                        }
                        
                        if task.id != entry.tasks.prefix(3).last?.id {
                            Divider().opacity(0.3)
                        }
                    }
                }
                Spacer(minLength: 0)
            }
        }
        .containerBackground(Color.offWhite, for: .widget)
    }
}

@main
struct SmartTaskWidget: Widget {
    let kind: String = "SmartTaskWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            SmartTaskWidgetEntryView(entry: entry)
        }
        .configurationDisplayName(LocalizedStringKey("widget_display_name"))
        .description(LocalizedStringKey("widget_description"))
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
