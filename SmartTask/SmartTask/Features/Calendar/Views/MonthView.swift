//
//  MonthView.swift
//  SmartTask
//

import SwiftData
import SwiftUI

struct MonthView: View {
    @Query private var tasks: [TaskItem]
    @Environment(\.modelContext) private var modelContext
    @State private var selectedDate: Date = Date()
    @State private var currentMonth: Date = Date().startOfMonth

    private let calendar = Calendar.current
    private let daysInWeek = 7

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 16) {
                    headerView

                    VStack(spacing: 8) {
                        weekdayHeaderView
                        daysGridView
                    }
                    .padding()
                    .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                    .glassEffect(
                        .clear.interactive(true), in: .rect(cornerRadius: 24, style: .continuous)
                    )
                    .padding(.horizontal)

                    selectedDateTasksView

                    Color.clear.frame(height: 120)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var headerView: some View {
        HStack {
            Button(action: previousMonth) {
                Image(systemName: "chevron.left")
                    .font(.title3.weight(.bold))
                    .foregroundStyle(Color.Brand.primary)
                    .frame(width: 44, height: 44)
                    .glassEffect(.clear.interactive(true), in: .circle)
            }

            Spacer()

            Text(currentMonth.formatted(.dateTime.month(.wide).year()))
                .font(.system(.title2, design: .rounded).weight(.bold))
                .foregroundStyle(Color.primary)

            Spacer()

            Button(action: nextMonth) {
                Image(systemName: "chevron.right")
                    .font(.title3.weight(.bold))
                    .foregroundStyle(Color.Brand.primary)
                    .frame(width: 44, height: 44)
                    .glassEffect(.clear.interactive(true), in: .circle)
            }
        }
        .padding(.horizontal)
    }

    private var weekdayHeaderView: some View {
        HStack(spacing: 0) {
            ForEach(calendar.shortWeekdaySymbols, id: \.self) { symbol in
                Text(symbol.uppercased())
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.secondary)
                    .frame(maxWidth: .infinity)
            }
        }
    }

    private var daysGridView: some View {
        let days = currentMonth.daysInMonth()
        let firstWeekdayIndex =
            (calendar.component(.weekday, from: currentMonth) - calendar.firstWeekday + 7) % 7

        let gridItems = Array(repeating: GridItem(.flexible(), spacing: 0), count: daysInWeek)

        return LazyVGrid(columns: gridItems, spacing: 12) {
            ForEach(0..<firstWeekdayIndex, id: \.self) { _ in
                Color.clear.frame(height: 44)
            }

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
            VStack(spacing: 4) {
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
                        if categories.count > 3 {
                            Circle()
                                .fill(Color.gray)
                                .frame(width: 4, height: 4)
                        }
                    }
                } else {
                    Color.clear.frame(height: 4)
                }
            }
            .frame(height: 50)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var selectedDateTasksView: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(
                selectedDate.isSameDay(as: Date())
                    ? "Aujourd'hui" : selectedDate.formatted(date: .abbreviated, time: .omitted)
            )
            .font(.system(.headline, design: .rounded))
            .foregroundStyle(Color.secondary)
            .padding(.horizontal)

            let dayTasks = tasksForDate(selectedDate)

            if dayTasks.isEmpty {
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
            } else {
                VStack(spacing: 8) {
                    ForEach(dayTasks) { task in
                        NavigationLink(destination: TaskDetailView(task: task)) {
                            TaskCard(task: task) {
                                withAnimation {
                                    let wasCompleted = task.isCompleted
                                    TaskService.shared.toggleCompletion(task, in: modelContext)
                                    if !wasCompleted {
                                        NotificationService.shared.cancelReminders(for: task)
                                    } else {
                                        Task {
                                            await NotificationService.shared.scheduleReminders(
                                                for: task)
                                        }
                                    }
                                }
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private func previousMonth() {
        withAnimation {
            if let newDate = calendar.date(byAdding: .month, value: -1, to: currentMonth) {
                currentMonth = newDate.startOfMonth
            }
        }
    }

    private func nextMonth() {
        withAnimation {
            if let newDate = calendar.date(byAdding: .month, value: 1, to: currentMonth) {
                currentMonth = newDate.startOfMonth
            }
        }
    }

    private func tasksForDate(_ date: Date) -> [TaskItem] {
        tasks.filter { task in
            guard let taskDate = task.dueDate else { return false }
            return taskDate.isSameDay(as: date)
        }
        .sorted {
            guard let d1 = $0.dueDate, let d2 = $1.dueDate else { return false }
            return d1 < d2
        }
    }
}

#Preview {
    MonthView()
        .modelContainer(for: TaskItem.self, inMemory: true)
}
