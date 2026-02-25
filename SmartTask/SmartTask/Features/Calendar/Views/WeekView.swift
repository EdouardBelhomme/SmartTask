//
//  WeekView.swift
//  SmartTask
//

import SwiftData
import SwiftUI

struct WeekView: View {
    @Query private var tasks: [TaskItem]
    @Environment(\.modelContext) private var modelContext
    @State private var selectedDate: Date = Date()
    @State private var currentWeek: Date = Date().startOfWeek

    private let calendar = Calendar.current

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 16) {
                    headerView

                    weekRowView
                        .padding()
                        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                        .glassEffect(
                            .clear.interactive(true),
                            in: .rect(cornerRadius: 24, style: .continuous)
                        )
                        .padding(.horizontal)

                    weekTasksView

                    Color.clear.frame(height: 120)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var headerView: some View {
        HStack {
            Button(action: previousWeek) {
                Image(systemName: "chevron.left")
                    .font(.title3.weight(.bold))
                    .foregroundStyle(Color.Brand.primary)
                    .frame(width: 44, height: 44)
            }

            Spacer()

            let monthName = currentWeek.formatted(.dateTime.month(.wide).year())
            Text(monthName)
                .font(.system(.title2, design: .rounded).weight(.bold))
                .foregroundStyle(Color.primary)

            Spacer()

            Button(action: nextWeek) {
                Image(systemName: "chevron.right")
                    .font(.title3.weight(.bold))
                    .foregroundStyle(Color.Brand.primary)
                    .frame(width: 44, height: 44)
            }
        }
        .padding(.horizontal)
    }

    private var weekRowView: some View {
        let days = currentWeek.daysInWeek()

        return HStack(spacing: 8) {
            ForEach(days, id: \.self) { day in
                dayCell(for: day)
            }
        }
    }

    private func dayCell(for date: Date) -> some View {
        let isSelected = date.isSameDay(as: selectedDate)
        let isToday = date.isToday
        let dayTasks = tasksForDate(date)

        let categories = Set(dayTasks.map { $0.category })

        return Button {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                selectedDate = date
            }
        } label: {
            VStack(spacing: 8) {
                Text(date.formatted(.dateTime.weekday(.narrow)))
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.secondary)

                Text(date.formatted(.dateTime.day()))
                    .font(
                        .system(size: 18, weight: isSelected ? .bold : .regular, design: .rounded)
                    )
                    .foregroundStyle(
                        isSelected ? .white : (isToday ? Color.Brand.primary : Color.primary)
                    )
                    .frame(width: 36, height: 36)
                    .background(
                        ZStack {
                            if isSelected {
                                Circle().fill(Color.Brand.primary)
                            } else if isToday {
                                Circle().stroke(Color.Brand.primary.opacity(0.3), lineWidth: 2)
                            }
                        }
                    )

                if !categories.isEmpty {
                    HStack(spacing: 3) {
                        ForEach(Array(categories.prefix(3)), id: \.self) { category in
                            Circle()
                                .fill(category.categoryColor)
                                .frame(width: 4, height: 4)
                        }
                    }
                } else {
                    Color.clear.frame(height: 4)
                }
            }
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var weekTasksView: some View {
        let days = currentWeek.daysInWeek()
        let now = Date()

        let futureDays = days.filter { $0.isSameDay(as: now) || $0 >= now.startOfDay }
        let pastDays = days.filter { $0 < now.startOfDay && !$0.isSameDay(as: now) }

        return VStack(alignment: .leading, spacing: 16) {
            ForEach(futureDays, id: \.self) { day in
                let dayTasks = tasksForDate(day)
                if !dayTasks.isEmpty {
                    daySectionView(date: day, tasks: dayTasks)
                }
            }

            if !pastDays.isEmpty {
                let pastWithTasks = pastDays.filter { !tasksForDate($0).isEmpty }
                if !pastWithTasks.isEmpty {
                    Text(LocalizedStringKey("overdue_section"))
                        .font(.system(.caption, design: .rounded).weight(.bold))
                        .foregroundStyle(Color.red.opacity(0.8))
                        .padding(.horizontal)

                    ForEach(pastWithTasks, id: \.self) { day in
                        daySectionView(date: day, tasks: tasksForDate(day))
                    }
                }
            }

            if days.allSatisfy({ tasksForDate($0).isEmpty }) {
                VStack(spacing: 8) {
                    Image(systemName: "calendar.badge.clock")
                        .font(.system(size: 32))
                        .foregroundStyle(Color.secondary.opacity(0.5))
                    Text(LocalizedStringKey("no_tasks_desc"))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .center)
                .padding(.top, 24)
            }
        }
    }

    private func daySectionView(date: Date, tasks: [TaskItem]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(
                date.isSameDay(as: Date())
                    ? "Aujourd'hui"
                    : date.formatted(.dateTime.weekday(.wide).day().month(.abbreviated))
            )
            .font(.system(.headline, design: .rounded))
            .foregroundStyle(date < Date().startOfDay ? Color.red.opacity(0.8) : Color.secondary)
            .padding(.horizontal)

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

    private func tasksForDate(_ date: Date) -> [TaskItem] {
        tasks.filter { task in
            guard let taskDate = task.dueDate, !task.isCompleted else { return false }
            return taskDate.isSameDay(as: date)
        }
        .sorted {
            guard let d1 = $0.dueDate, let d2 = $1.dueDate else { return false }
            return d1 < d2
        }
    }

    private func previousWeek() {
        withAnimation {
            if let newDate = calendar.date(byAdding: .weekOfYear, value: -1, to: currentWeek) {
                currentWeek = newDate.startOfWeek
            }
        }
    }

    private func nextWeek() {
        withAnimation {
            if let newDate = calendar.date(byAdding: .weekOfYear, value: 1, to: currentWeek) {
                currentWeek = newDate.startOfWeek
            }
        }
    }
}

#Preview {
    WeekView()
        .modelContainer(for: TaskItem.self, inMemory: true)
}
