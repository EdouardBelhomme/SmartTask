//
//  SmartTaskWidget.swift
//  SmartTask
//
//  Created by Edouard Belhomme on 28/01/2026.
//

import AppIntents
import SwiftData
import SwiftUI
import WidgetKit

struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> SimpleEntry {
        SimpleEntry(date: Date(), tasks: [])
    }

    func getSnapshot(in context: Context, completion: @escaping (SimpleEntry) -> Void) {
        completion(SimpleEntry(date: Date(), tasks: []))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<SimpleEntry>) -> Void) {
        let tasks = fetchTasks()
        let entry = SimpleEntry(date: Date(), tasks: tasks)
        let timeline = Timeline(entries: [entry], policy: .atEnd)
        completion(timeline)
    }

    private func fetchTasks() -> [SimpleTask] {
        guard
            let groupURL = FileManager.default.containerURL(
                forSecurityApplicationGroupIdentifier: "group.com.belhomme.SmartTask")
        else {
            return []
        }

        if !FileManager.default.fileExists(atPath: groupURL.path) {
            try? FileManager.default.createDirectory(
                at: groupURL, withIntermediateDirectories: true)
        }

        do {
            let storeURL = groupURL.appendingPathComponent("SmartTask.sqlite")
            let container = try ModelContainer(
                for: TaskItem.self, configurations: ModelConfiguration(url: storeURL))

            let contextName =
                UserDefaults(suiteName: "group.com.belhomme.SmartTask")?.string(
                    forKey: "currentContext") ?? "All"

            let descriptor = FetchDescriptor<TaskItem>(
                predicate: #Predicate<TaskItem> { !$0.isCompleted },
                sortBy: [
                    SortDescriptor(\.dueDate, order: .forward),
                    SortDescriptor(\.createdAt, order: .reverse),
                ]
            )

            let context = ModelContext(container)
            let allTasks = try context.fetch(descriptor)

            let filtered =
                contextName == "All"
                ? allTasks
                : allTasks.filter { $0.category == contextName }

            let rootTasks = filtered.filter { $0.parentTask == nil }

            return rootTasks.map { SimpleTask(id: $0.id, title: $0.title, dueDate: $0.dueDate) }
        } catch {
            return []
        }
    }
}

struct SimpleTask: Identifiable {
    let id: UUID
    let title: String
    let dueDate: Date?
}

struct SimpleEntry: TimelineEntry {
    let date: Date
    let tasks: [SimpleTask]
}

struct SmartTaskWidgetEntryView: View {
    var entry: Provider.Entry
    @Environment(\.colorScheme) var colorScheme

    private var hour: Int {
        Calendar.current.component(.hour, from: entry.date)
    }

    private var themeGradient: LinearGradient {
        let theme = AppTheme.current
        if colorScheme == .dark {
            return LinearGradient(
                colors: [Color.black, theme.primary.opacity(0.15)],
                startPoint: .top,
                endPoint: .bottom
            )
        }
        return LinearGradient(
            colors: [theme.primary.opacity(0.1), theme.secondary.opacity(0.15)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    private var themeAccent: Color {
        return AppTheme.current.primary
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {

            HStack {
                Image(systemName: "sparkles")
                    .foregroundStyle(themeAccent)
                    .font(.system(size: 14, weight: .bold))
                Text("SmartTask")
                    .font(.system(.caption, design: .rounded).weight(.black))
                    .foregroundStyle(themeAccent)
                Spacer()
            }
            .padding(.bottom, 12)

            if entry.tasks.isEmpty {
                Spacer()
                Text(LocalizedStringKey("widget_empty_state"))
                    .font(.system(.footnote, design: .rounded).weight(.medium))
                    .foregroundStyle(
                        colorScheme == .dark ? .secondary : Color.darkText.opacity(0.6)
                    )
                    .frame(maxWidth: .infinity, alignment: .center)
                Spacer()
            } else {
                VStack(alignment: .leading, spacing: 10) {
                    ForEach(entry.tasks.prefix(3)) { task in
                        HStack(spacing: 8) {
                            Button(intent: CompleteTaskIntent(taskId: task.id)) {
                                ZStack {
                                    Circle()
                                        .stroke(themeAccent.opacity(0.5), lineWidth: 2)
                                        .frame(width: 22, height: 22)
                                    Circle()
                                        .fill(themeAccent.opacity(0.1))
                                        .frame(width: 14, height: 14)
                                }
                            }
                            .buttonStyle(.plain)

                            VStack(alignment: .leading, spacing: 0) {
                                Text(task.title)
                                    .font(.system(.footnote, design: .rounded).weight(.semibold))
                                    .lineLimit(1)
                                    .foregroundStyle(colorScheme == .dark ? .white : Color.darkText)

                                if let dueDate = task.dueDate {
                                    Text(dueDate, format: .dateTime.hour().minute())
                                        .font(.system(size: 9, weight: .medium, design: .rounded))
                                        .foregroundStyle(themeAccent.opacity(0.8))
                                }
                            }
                        }

                        if task.id != entry.tasks.prefix(3).last?.id {
                            Divider().opacity(colorScheme == .dark ? 0.1 : 0.3)
                        }
                    }
                }
                Spacer(minLength: 0)
            }
        }
        .containerBackground(themeGradient, for: .widget)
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
