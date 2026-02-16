//
//  TaskListView.swift
//  SmartTask
//
//  Created by Edouard Belhomme on 22/01/2026.
//

import SwiftData
import SwiftUI
import WidgetKit

/// Main view displaying the user's tasks.
/// Features a context-aware header, horizontal filter chips, and a scrollable task list.
struct TaskListView: View {
    @Environment(AppState.self) private var appState
    @Environment(AppContainer.self) private var appContainer
    @Environment(\.modelContext) private var modelContext
    @Query private var profiles: [UserProfile]

    @State private var showingAddTask = false
    @State private var showingSettings = false
    @State private var showConfetti = false

    var userName: String {
        profiles.first?.name ?? "Guest"
    }

    var greetingText: String {
        let hour = Calendar.current.component(.hour, from: Date())
        let key: String
        if hour < 12 {
            key = "greeting_morning"
        } else if hour < 18 {
            key = "greeting_afternoon"
        } else {
            key = "greeting_evening"
        }

        let format = NSLocalizedString(key, comment: "")
        return String(format: format, userName)
    }

    var body: some View {
        ZStack(alignment: .bottom) {

            Color.clear.adaptiveBackground().ignoresSafeArea()

            List {

                Group {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(Date().formatted(date: .complete, time: .omitted).capitalized)
                            .font(.system(.caption, design: .rounded).weight(.bold))
                            .foregroundStyle(.secondary)
                            .padding(.top, 4)

                        HStack(alignment: .top) {
                            Text(greetingText)
                                .font(.system(size: 34, weight: .black, design: .rounded))
                                .foregroundStyle(Color.darkText)
                            Spacer()
                            Button {
                                showingSettings = true
                            } label: {
                                Image(systemName: "person.crop.circle.fill")
                                    .font(.system(size: 32))
                                    .foregroundStyle(Color.gray.opacity(0.8))
                                    .padding(8)
                                    .adaptiveBackground()
                                    .clipShape(Circle())
                                    .shadow(color: .black.opacity(0.05), radius: 5)
                            }
                        }
                    }
                    .padding(.horizontal, 8)
                    .padding(.bottom, 4)
                }
                .listRowSeparator(.hidden)
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets(top: 16, leading: 16, bottom: 0, trailing: 16))

                Section {
                    FilteredTaskList(filter: appState.currentContext, showConfetti: $showConfetti)
                } header: {
                    VStack(spacing: 0) {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                FilterChip(
                                    title: NSLocalizedString("filter_all", comment: ""),
                                    icon: "tray.full", isSelected: appState.currentContext == "All"
                                ) {
                                    withAnimation { appState.currentContext = "All" }
                                }
                                FilterChip(
                                    title: NSLocalizedString("category_personal", comment: ""),
                                    icon: "person.fill", color: Color.Brand.personal,
                                    isSelected: appState.currentContext == "Personal"
                                ) {
                                    withAnimation { appState.currentContext = "Personal" }
                                }
                                FilterChip(
                                    title: NSLocalizedString("category_work", comment: ""),
                                    icon: "briefcase.fill", color: Color.Brand.work,
                                    isSelected: appState.currentContext == "Work"
                                ) {
                                    withAnimation { appState.currentContext = "Work" }
                                }
                                FilterChip(
                                    title: NSLocalizedString("category_shopping", comment: ""),
                                    icon: "cart.fill", color: Color.Brand.shopping,
                                    isSelected: appState.currentContext == "Shopping"
                                ) {
                                    withAnimation { appState.currentContext = "Shopping" }
                                }
                                FilterChip(
                                    title: NSLocalizedString("category_health", comment: ""),
                                    icon: "heart.fill", color: Color.Brand.health,
                                    isSelected: appState.currentContext == "Health"
                                ) {
                                    withAnimation { appState.currentContext = "Health" }
                                }
                            }
                            .padding(.horizontal, 24)
                            .padding(.vertical, 12)
                        }

                        FilteredTaskSummary(filter: appState.currentContext)
                            .padding(.horizontal, 16)
                            .padding(.bottom, 4)
                    }
                    .adaptiveBackground()
                    .listRowInsets(EdgeInsets())
                }
            }
            .listStyle(.plain)
            .scrollIndicators(.hidden)
            .scrollDismissesKeyboard(.interactively)
            .contentMargins(.bottom, 100, for: .scrollContent)
            .adaptiveBackground()

            Button(action: { showingAddTask = true }) {
                Image(systemName: "plus")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 64, height: 64)
                    .background(Color.Brand.primary)
                    .clipShape(Circle())
                    .shadow(color: Color.Brand.primary.opacity(0.3), radius: 10, x: 0, y: 5)
            }
            .padding(.trailing, 24)
            .padding(.bottom, 30)
            .frame(maxWidth: .infinity, alignment: .trailing)
            .accessibilityIdentifier("addTaskButton")

            if showConfetti {
                ConfettiView()
                    .ignoresSafeArea()
                    .allowsHitTesting(false)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .sheet(isPresented: $showingAddTask) { AddTaskView() }
        .sheet(isPresented: $showingSettings) { SettingsView() }
    }
}

/// A sub-view that queries and displays tasks based on a specific category filter.
struct FilteredTaskList: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var tasks: [TaskItem]
    @Binding var showConfetti: Bool

    init(filter: String, showConfetti: Binding<Bool>) {
        self._showConfetti = showConfetti
        if filter == "All" {
            _tasks = Query(sort: \TaskItem.createdAt, order: .reverse)
        } else {
            _tasks = Query(
                filter: #Predicate<TaskItem> { $0.category == filter }, sort: \TaskItem.createdAt,
                order: .reverse)
        }
    }

    private var rootTasks: [TaskItem] {
        tasks.filter { $0.parentTask == nil }
            .sorted { lhs, rhs in
                if lhs.isCompleted != rhs.isCompleted {
                    return !lhs.isCompleted
                }
                return lhs.createdAt > rhs.createdAt
            }
    }

    var body: some View {
        if rootTasks.isEmpty {
            VStack(spacing: 16) {
                Image(systemName: "sparkles")
                    .font(.system(size: 60))
                    .foregroundStyle(Color.Brand.primary.opacity(0.5))
                    .padding()
                    .adaptiveBackground()
                    .clipShape(Circle())
                    .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 5)

                Text(LocalizedStringKey("no_tasks_title"))
                    .font(.system(.title2, design: .rounded).weight(.bold))
                    .foregroundStyle(Color.darkText)

                Text(LocalizedStringKey("no_tasks_desc"))
                    .font(.system(.body, design: .rounded))
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, minHeight: 300)
            .listRowSeparator(.hidden)
            .listRowBackground(Color.clear)
        } else {
            ForEach(rootTasks) { task in
                ZStack {
                    NavigationLink(destination: TaskDetailView(task: task)) {
                        EmptyView()
                    }
                    .opacity(0)

                    TaskCard(task: task) {
                        withAnimation {
                            let wasCompleted = task.isCompleted
                            TaskService.shared.toggleCompletion(task, in: modelContext)

                            if !wasCompleted {

                                NotificationService.shared.cancelReminders(for: task)
                                showConfetti = true
                                let generator = UINotificationFeedbackGenerator()
                                generator.notificationOccurred(.success)

                                DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                                    showConfetti = false
                                }
                            } else {

                                NotificationService.shared.scheduleReminders(for: task)
                            }
                        }
                    }
                }
                .listRowInsets(EdgeInsets(top: 8, leading: 0, bottom: 8, trailing: 0))
                .listRowSeparator(.hidden)
                .listRowBackground(Color.clear)
                .buttonStyle(.plain)
                .contextMenu {
                    Button(role: .destructive) {
                        NotificationService.shared.cancelReminders(for: task)
                        modelContext.delete(task)
                        try? modelContext.save()
                        WidgetCenter.shared.reloadAllTimelines()
                    } label: {
                        Label("delete_button", systemImage: "trash")
                    }
                }
                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                    Button(role: .destructive) {
                        NotificationService.shared.cancelReminders(for: task)
                        modelContext.delete(task)
                        try? modelContext.save()
                        WidgetCenter.shared.reloadAllTimelines()
                    } label: {
                        Label("delete_button", systemImage: "trash")
                    }
                }
            }
        }
    }
}

struct FilteredTaskSummary: View {
    @Query private var tasks: [TaskItem]

    init(filter: String) {
        if filter == "All" {
            _tasks = Query(sort: \TaskItem.createdAt, order: .reverse)
        } else {
            _tasks = Query(
                filter: #Predicate<TaskItem> { $0.category == filter }, sort: \TaskItem.createdAt,
                order: .reverse)
        }
    }

    var body: some View {
        HStack {
            let rootTasks = tasks.filter { $0.parentTask == nil }
            let count = rootTasks.filter { !$0.isCompleted }.count
            VStack(alignment: .leading) {
                Text("\(count)")
                    .font(.system(size: 42, weight: .heavy, design: .rounded))
                    .foregroundStyle(Color.Brand.primary)

                Text(
                    count == 0
                        ? LocalizedStringKey("all_done_summary")
                        : LocalizedStringKey("tasks_remaining_summary")
                )
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.secondary)
            }

            Spacer()

            ZStack {
                Circle().stroke(Color.Brand.personal.opacity(0.2), lineWidth: 8)
                let completed = tasks.filter { $0.isCompleted }.count
                let total = tasks.count
                let progress = total > 0 ? Double(completed) / Double(total) : 0.0

                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(
                        Color.Gradients.primary,
                        style: StrokeStyle(lineWidth: 8, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))
                    .animation(.easeOut(duration: 1.0), value: progress)
            }
            .frame(width: 60, height: 60)
        }
        .padding(20)
        .cardStyle()
    }
}

#Preview {
    TaskListView()
        .modelContainer(for: TaskItem.self, inMemory: true)
        .environment(AppState.shared)
        .environment(AppContainer.shared)
}
