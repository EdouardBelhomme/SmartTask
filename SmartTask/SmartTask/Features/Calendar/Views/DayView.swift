//
//  DayView.swift
//  SmartTask
//

import SwiftData
import SwiftUI

struct DayView: View {
    @Query private var tasks: [TaskItem]
    @Environment(\.modelContext) private var modelContext
    @State private var selectedDate: Date = Date()

    private let calendar = Calendar.current

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 16) {
                    headerView

                    let dayTasks = tasksForDate(selectedDate)

                    if dayTasks.isEmpty {
                        emptyStateView
                    } else {
                        timelineView(tasks: dayTasks)
                    }

                    Color.clear.frame(height: 120)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var headerView: some View {
        HStack {
            Button(action: previousDay) {
                Image(systemName: "chevron.left")
                    .font(.title3.weight(.bold))
                    .foregroundStyle(Color.Brand.primary)
                    .frame(width: 44, height: 44)
                    .glassEffect(.clear.interactive(true), in: .circle)
            }

            Spacer()

            VStack {
                Text(
                    selectedDate.isSameDay(as: Date())
                        ? "Aujourd'hui" : selectedDate.formatted(.dateTime.weekday(.wide))
                )
                .font(.system(.title2, design: .rounded).weight(.bold))
                .foregroundStyle(Color.primary)
                Text(selectedDate.formatted(.dateTime.day().month(.wide)))
                    .font(.system(.subheadline, design: .rounded))
                    .foregroundStyle(Color.secondary)
            }

            Spacer()

            Button(action: nextDay) {
                Image(systemName: "chevron.right")
                    .font(.title3.weight(.bold))
                    .foregroundStyle(Color.Brand.primary)
                    .frame(width: 44, height: 44)
                    .glassEffect(.clear.interactive(true), in: .circle)
            }
        }
        .padding(.horizontal)
    }

    private var emptyStateView: some View {
        VStack(spacing: 12) {
            Spacer()
            Image(systemName: "cup.and.saucer")
                .font(.system(size: 48))
                .foregroundStyle(Color.secondary.opacity(0.5))
            Text(LocalizedStringKey("no_tasks_title"))
                .font(.system(.headline, design: .rounded))
                .foregroundStyle(Color.primary)
            Text(LocalizedStringKey("no_tasks_desc"))
                .font(.system(.subheadline, design: .rounded))
                .foregroundStyle(Color.secondary)
            Spacer()
        }
    }

    private func timelineView(tasks: [TaskItem]) -> some View {
        VStack(spacing: 8) {
            ForEach(tasks) { task in
                NavigationLink(destination: TaskDetailView(task: task)) {
                    TaskCard(task: task) {
                        withAnimation {
                            let wasCompleted = task.isCompleted
                            TaskService.shared.toggleCompletion(task, in: modelContext)

                            if !wasCompleted {
                                NotificationService.shared.cancelReminders(for: task)
                            } else {
                                Task {
                                    await NotificationService.shared.scheduleReminders(for: task)
                                }
                            }
                        }
                    }
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func previousDay() {
        withAnimation {
            if let newDate = calendar.date(byAdding: .day, value: -1, to: selectedDate) {
                selectedDate = newDate
            }
        }
    }

    private func nextDay() {
        withAnimation {
            if let newDate = calendar.date(byAdding: .day, value: 1, to: selectedDate) {
                selectedDate = newDate
            }
        }
    }

    private func tasksForDate(_ date: Date) -> [TaskItem] {
        let now = Date()
        return tasks.filter { task in
            guard let taskDate = task.dueDate, !task.isCompleted else { return false }
            return taskDate.isSameDay(as: date)
        }
        .sorted { a, b in
            guard let d1 = a.dueDate, let d2 = b.dueDate else { return false }
            let a_past = d1 < now && !d1.isSameDay(as: now)
            let b_past = d2 < now && !d2.isSameDay(as: now)
            if a_past != b_past { return !a_past }
            return d1 < d2
        }
    }
}

#Preview {
    DayView()
        .modelContainer(for: TaskItem.self, inMemory: true)
}
