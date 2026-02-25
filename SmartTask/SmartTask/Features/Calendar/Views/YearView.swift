//
//  YearView.swift
//  SmartTask
//

import SwiftData
import SwiftUI

struct YearView: View {
    @Query private var tasks: [TaskItem]
    @State private var currentYear: Date = Date()
    @State private var selectedDate: Date = Date()

    private let calendar = Calendar.current

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 16) {
                    headerView

                    LazyVGrid(
                        columns: Array(repeating: GridItem(.flexible(), spacing: 16), count: 3),
                        spacing: 24
                    ) {
                        ForEach(monthsInYear(), id: \.self) { monthDate in
                            miniMonthView(for: monthDate)
                        }
                    }
                    .padding()
                    .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                    .glassEffect(
                        .clear.interactive(true), in: .rect(cornerRadius: 24, style: .continuous)
                    )
                    .padding(.horizontal)

                    yearTasksView

                    Color.clear.frame(height: 120)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var headerView: some View {
        HStack {
            Button(action: previousYear) {
                Image(systemName: "chevron.left")
                    .font(.title3.weight(.bold))
                    .foregroundStyle(Color.Brand.primary)
                    .frame(width: 44, height: 44)
            }

            Spacer()

            Text(currentYear.formatted(.dateTime.year()))
                .font(.system(.title2, design: .rounded).weight(.bold))
                .foregroundStyle(Color.primary)

            Spacer()

            Button(action: nextYear) {
                Image(systemName: "chevron.right")
                    .font(.title3.weight(.bold))
                    .foregroundStyle(Color.Brand.primary)
                    .frame(width: 44, height: 44)
            }
        }
        .padding(.horizontal)
    }

    private func miniMonthView(for monthDate: Date) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(monthDate.formatted(.dateTime.month(.wide)))
                .font(.system(size: 14, weight: .bold, design: .rounded))
                .foregroundStyle(Color.primary)

            let days = monthDate.daysInMonth()
            let firstWeekdayIndex =
                (calendar.component(.weekday, from: monthDate.startOfMonth) - calendar.firstWeekday
                    + 7) % 7

            let gridItems = Array(repeating: GridItem(.flexible(), spacing: 2), count: 7)

            LazyVGrid(columns: gridItems, spacing: 2) {
                ForEach(0..<firstWeekdayIndex, id: \.self) { _ in
                    Color.clear.frame(height: 12)
                }

                ForEach(days, id: \.self) { day in
                    let hasTasks = !tasksForDate(day).isEmpty
                    let isSelected = calendar.isDate(day, inSameDayAs: selectedDate)
                    MiniDayCell(
                        date: day,
                        hasTasks: hasTasks,
                        isSelected: isSelected
                    ) {
                        withAnimation {
                            selectedDate = day
                        }
                    }
                }
            }
        }
    }

    private struct MiniDayCell: View {
        let date: Date
        let hasTasks: Bool
        let isSelected: Bool
        let action: () -> Void
        private let calendar = Calendar.current

        var body: some View {
            let isToday = date.isToday

            Button(action: action) {
                ZStack {
                    if isSelected {
                        Circle()
                            .fill(Color.Brand.primary)
                            .shadow(color: Color.Brand.primary.opacity(0.3), radius: 2)
                    } else if isToday {
                        Circle().stroke(Color.Brand.primary, lineWidth: 1.5)
                    } else if hasTasks {
                        Circle().fill(Color.Brand.primary.opacity(0.2))
                    } else {
                        Circle().fill(Color.clear)
                    }

                    Text(date.formatted(.dateTime.day()))
                        .font(
                            .system(
                                size: 8, weight: (isToday || isSelected) ? .bold : .regular,
                                design: .rounded)
                        )
                        .foregroundStyle(isSelected ? .white : .primary)
                        .minimumScaleFactor(0.5)
                }
                .frame(height: 12)
            }
            .buttonStyle(.plain)
        }
    }

    private func monthsInYear() -> [Date] {
        var months: [Date] = []
        let startOfYear = calendar.date(from: calendar.dateComponents([.year], from: currentYear))!

        for i in 0..<12 {
            if let month = calendar.date(byAdding: .month, value: i, to: startOfYear) {
                months.append(month)
            }
        }
        return months
    }

    private func previousYear() {
        withAnimation {
            if let newDate = calendar.date(byAdding: .year, value: -1, to: currentYear) {
                currentYear = newDate
            }
        }
    }

    private func nextYear() {
        withAnimation {
            if let newDate = calendar.date(byAdding: .year, value: 1, to: currentYear) {
                currentYear = newDate
            }
        }
    }

    @Environment(\.modelContext) private var modelContext

    private var yearTasksView: some View {
        let months = monthsInYear()
        let now = Date()
        let currentMonthStart = now.startOfMonth

        let futureMonths = months.filter { $0 >= currentMonthStart }
        let pastMonths = months.filter { $0 < currentMonthStart }

        return VStack(alignment: .leading, spacing: 20) {
            ForEach(futureMonths, id: \.self) { monthDate in
                let monthDays = monthDate.daysInMonth()
                let daysWithTasks = monthDays.filter { !tasksForDate($0).isEmpty }
                if !daysWithTasks.isEmpty {
                    monthSectionView(monthDate: monthDate, daysWithTasks: daysWithTasks)
                }
            }

            if !pastMonths.isEmpty {
                let pastWithTasks = pastMonths.filter { month in
                    month.daysInMonth().contains { !tasksForDate($0).isEmpty }
                }
                if !pastWithTasks.isEmpty {
                    Text(LocalizedStringKey("overdue_section"))
                        .font(.system(.caption, design: .rounded).weight(.bold))
                        .foregroundStyle(Color.red.opacity(0.8))
                        .padding(.horizontal)

                    ForEach(pastWithTasks, id: \.self) { monthDate in
                        let monthDays = monthDate.daysInMonth()
                        let daysWithTasks = monthDays.filter { !tasksForDate($0).isEmpty }
                        monthSectionView(monthDate: monthDate, daysWithTasks: daysWithTasks)
                    }
                }
            }

            let allEmpty = months.allSatisfy { month in
                month.daysInMonth().allSatisfy { tasksForDate($0).isEmpty }
            }
            if allEmpty {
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

    private func monthSectionView(monthDate: Date, daysWithTasks: [Date]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(monthDate.formatted(.dateTime.month(.wide)))
                .font(.system(.title3, design: .rounded).weight(.bold))
                .foregroundStyle(
                    monthDate < Date().startOfMonth ? Color.red.opacity(0.8) : Color.primary
                )
                .padding(.horizontal)

            ForEach(daysWithTasks, id: \.self) { day in
                daySectionView(date: day, tasks: tasksForDate(day))
            }
        }
    }

    private func daySectionView(date: Date, tasks: [TaskItem]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(
                date.isSameDay(as: Date())
                    ? "Aujourd'hui"
                    : date.formatted(.dateTime.weekday(.wide).day())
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
    }
}

#Preview {
    YearView()
        .modelContainer(for: TaskItem.self, inMemory: true)
}
