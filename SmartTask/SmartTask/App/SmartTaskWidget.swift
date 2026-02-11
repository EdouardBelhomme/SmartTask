//
//  SmartTaskWidget.swift
//  SmartTask
//
//  Created by Edouard Belhomme on 28/01/2026.
//

import WidgetKit
import SwiftUI
import SwiftData
import AppIntents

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
            
            // Exclude subtasks from widget
            let rootTasks = filtered.filter { $0.parentTask == nil }
                
            return rootTasks.map { SimpleTask(id: $0.id, title: $0.title) }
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
    @Environment(\.colorScheme) var colorScheme
    
    private var hour: Int {
        Calendar.current.component(.hour, from: entry.date)
    }
    
    // Dégradés temporels adaptés
    private var timeGradient: LinearGradient {
        if colorScheme == .dark {
            return LinearGradient(
                colors: [Color.black, Color(hex: "1C1C1E")],
                startPoint: .top,
                endPoint: .bottom
            )
        }
        
        switch hour {
        case 6..<12:
            return LinearGradient(colors: [Color(hex: "FFF1E6"), Color(hex: "F7D9C4")], startPoint: .topLeading, endPoint: .bottomTrailing)
        case 12..<18:
            return LinearGradient(colors: [Color(hex: "F6F3EE"), Color(hex: "EBDCCF")], startPoint: .topLeading, endPoint: .bottomTrailing)
        case 18..<22:
            return LinearGradient(colors: [Color(hex: "F2E9E4"), Color(hex: "DDBEA9")], startPoint: .topLeading, endPoint: .bottomTrailing)
        default:
            return LinearGradient(colors: [Color(hex: "EAE2D9"), Color(hex: "B7B7A4")], startPoint: .topLeading, endPoint: .bottomTrailing)
        }
    }
    
    private var timeAccent: Color {
        return Color(hex: "E07A5F")
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header fixe en haut
            HStack {
                Image(systemName: "sparkles")
                    .foregroundStyle(timeAccent)
                    .font(.system(size: 14, weight: .bold))
                Text("SmartTask")
                    .font(.system(.caption, design: .rounded).weight(.black))
                    .foregroundStyle(timeAccent)
                Spacer()
            }
            .padding(.bottom, 12)
            
            if entry.tasks.isEmpty {
                Spacer()
                Text(LocalizedStringKey("widget_empty_state"))
                    .font(.system(.footnote, design: .rounded).weight(.medium))
                    .foregroundStyle(colorScheme == .dark ? .secondary : Color.darkText.opacity(0.6))
                    .frame(maxWidth: .infinity, alignment: .center)
                Spacer()
            } else {
                VStack(alignment: .leading, spacing: 10) {
                    ForEach(entry.tasks.prefix(3)) { task in
                        HStack(spacing: 8) {
                            Button(intent: CompleteTaskIntent(taskId: task.id)) {
                                ZStack {
                                    Circle()
                                        .stroke(timeAccent.opacity(0.5), lineWidth: 2)
                                        .frame(width: 22, height: 22)
                                    Circle()
                                        .fill(timeAccent.opacity(0.1))
                                        .frame(width: 14, height: 14)
                                }
                            }
                            .buttonStyle(.plain)
                            
                            Text(task.title)
                                .font(.system(.footnote, design: .rounded).weight(.semibold))
                                .lineLimit(1)
                                .foregroundStyle(colorScheme == .dark ? .white : Color.darkText)
                        }
                        
                        if task.id != entry.tasks.prefix(3).last?.id {
                            Divider().opacity(colorScheme == .dark ? 0.1 : 0.3)
                        }
                    }
                }
                Spacer(minLength: 0)
            }
        }
        .containerBackground(timeGradient, for: .widget)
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