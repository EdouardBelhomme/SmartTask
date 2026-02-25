//
//  AddTaskView.swift
//  SmartTask
//
//  Created by Edouard Belhomme on 22/01/2026.
//

import SwiftData
import SwiftUI
import WidgetKit

struct AddTaskView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var title: String = ""
    @State private var details: String = ""
    @State private var dueDate: Date = Date()
    @State private var hasDueDate: Bool = false
    @State private var category: String = "Personal"

    @State private var reminder24h: Bool = false
    @State private var reminder1h: Bool = true
    @State private var reminderAtDeadline: Bool = true

    @State private var recurrenceInterval: String = "none"
    private let recurrenceOptions = ["daily", "weekly", "monthly", "yearly"]

    @State private var datePulse: Bool = false
    @State private var categoryPulse: Bool = false

    @State private var showSubtaskConfirmation: Bool = false
    @State private var detectedSubtaskTitle: String = ""
    @State private var detectedSubtasks: [String] = []

    private let parser = NLPParser()
    let categories = ["Personal", "Work", "Shopping", "Health"]

    var body: some View {
        ZStack(alignment: .bottom) {
            Color.clear.adaptiveBackground().ignoresSafeArea()

            VStack(alignment: .leading, spacing: 0) {

                HStack {
                    Text(LocalizedStringKey("new_task_title"))
                        .font(.system(.title, design: .rounded).weight(.heavy))
                        .foregroundStyle(Color.darkText)

                    Spacer()

                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(.secondary)
                            .padding(10)
                            .adaptiveBackground()
                            .clipShape(Circle())
                            .shadow(color: .black.opacity(0.05), radius: 5)
                    }
                }
                .padding(24)

                ScrollView {
                    VStack(spacing: 20) {

                        VStack(alignment: .leading, spacing: 20) {

                            VStack(alignment: .leading, spacing: 8) {
                                Text(LocalizedStringKey("task_title_label"))
                                    .font(.system(size: 10, weight: .bold, design: .rounded))
                                    .foregroundStyle(.tertiary)

                                TextField(
                                    LocalizedStringKey("task_title_placeholder"), text: $title,
                                    axis: .vertical
                                )
                                .font(.system(.title3, design: .rounded).weight(.semibold))
                                .foregroundStyle(Color.darkText)
                                .accessibilityIdentifier("taskTitleField")
                                .onChange(of: title) { _, newValue in
                                    guard !newValue.isEmpty else { return }

                                    let results = parser.parseComplexIntent(newValue)
                                    if let result = results.first {

                                        if let detectedDate = result.date {
                                            if !hasDueDate
                                                || abs(detectedDate.timeIntervalSince(dueDate)) > 60
                                            {
                                                withAnimation(
                                                    .spring(response: 0.4, dampingFraction: 0.6)
                                                ) {
                                                    dueDate = detectedDate
                                                    hasDueDate = true
                                                    datePulse = true
                                                }

                                                DispatchQueue.main.asyncAfter(
                                                    deadline: .now() + 0.5
                                                ) {
                                                    datePulse = false
                                                }
                                            }
                                        }

                                        if let detectedCategory = result.category,
                                            detectedCategory != category
                                        {
                                            withAnimation(
                                                .spring(response: 0.4, dampingFraction: 0.6)
                                            ) {
                                                category = detectedCategory
                                                categoryPulse = true
                                            }

                                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                                                categoryPulse = false
                                            }
                                        }

                                        let detectedRecurrence = results.compactMap(\.recurrence)
                                            .first
                                        if let detectedRecurrence,
                                            detectedRecurrence != recurrenceInterval
                                        {
                                            withAnimation(
                                                .spring(response: 0.4, dampingFraction: 0.6)
                                            ) {
                                                recurrenceInterval = detectedRecurrence

                                                if !hasDueDate {
                                                    hasDueDate = true
                                                    dueDate = Date()
                                                    datePulse = true
                                                }
                                            }
                                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                                                datePulse = false
                                            }
                                        }

                                        if let detectedDetails = result.details {
                                            withAnimation {
                                                details = detectedDetails
                                            }
                                        }
                                    }
                                }
                            }

                            Divider()

                            VStack(alignment: .leading, spacing: 8) {
                                Text(LocalizedStringKey("notes_section"))
                                    .font(.system(size: 10, weight: .bold, design: .rounded))
                                    .foregroundStyle(.tertiary)

                                TextField(
                                    LocalizedStringKey("notes_placeholder"), text: $details,
                                    axis: .vertical
                                )
                                .font(.system(.body, design: .rounded))
                                .foregroundStyle(Color.darkText)
                            }

                            Divider()

                            VStack(alignment: .leading, spacing: 12) {
                                Text(LocalizedStringKey("category_section"))
                                    .font(.system(size: 10, weight: .bold, design: .rounded))
                                    .foregroundStyle(.tertiary)

                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 10) {
                                        ForEach(categories, id: \.self) { cat in
                                            CategoryChip(category: cat, isSelected: category == cat)
                                            {
                                                withAnimation { category = cat }
                                            }
                                            .scaleEffect(
                                                (categoryPulse && category == cat) ? 1.1 : 1.0
                                            )
                                            .animation(
                                                .spring(response: 0.3, dampingFraction: 0.5),
                                                value: categoryPulse)
                                        }
                                    }
                                }
                            }

                            Divider()

                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    Label(
                                        LocalizedStringKey("due_date_section"),
                                        systemImage: "calendar"
                                    )
                                    .font(.system(size: 10, weight: .bold, design: .rounded))
                                    .foregroundStyle(.tertiary)
                                    Spacer()
                                    Toggle("", isOn: $hasDueDate)
                                        .labelsHidden()
                                        .tint(Color.Brand.primary)
                                        .scaleEffect(datePulse ? 1.1 : 1.0)
                                        .animation(
                                            .spring(response: 0.3, dampingFraction: 0.5),
                                            value: datePulse)
                                }

                                if hasDueDate {
                                    DatePicker(
                                        "", selection: $dueDate,
                                        displayedComponents: [.date, .hourAndMinute]
                                    )
                                    .datePickerStyle(.compact)
                                    .labelsHidden()
                                    .transition(.move(edge: .top).combined(with: .opacity))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 8)
                                            .stroke(
                                                Color.Brand.primary.opacity(datePulse ? 0.5 : 0),
                                                lineWidth: 2
                                            )
                                            .scaleEffect(datePulse ? 1.05 : 1.0)
                                            .opacity(datePulse ? 1 : 0)
                                    )
                                    .animation(.default, value: datePulse)

                                    VStack(alignment: .leading, spacing: 10) {
                                        Text(LocalizedStringKey("reminders_section"))
                                            .font(
                                                .system(size: 10, weight: .bold, design: .rounded)
                                            )
                                            .foregroundStyle(.tertiary)

                                        HStack(spacing: 8) {
                                            ReminderChip(title: "24h", isSelected: reminder24h) {
                                                reminder24h.toggle()
                                            }
                                            ReminderChip(title: "1h", isSelected: reminder1h) {
                                                reminder1h.toggle()
                                            }
                                            ReminderChip(
                                                title: String(localized: "reminder_deadline"),
                                                isSelected: reminderAtDeadline
                                            ) { reminderAtDeadline.toggle() }
                                        }
                                    }
                                    .padding(.top, 8)
                                    .transition(.opacity)

                                    VStack(alignment: .leading, spacing: 10) {
                                        HStack {
                                            Text(LocalizedStringKey("recurrence_section"))
                                                .font(
                                                    .system(
                                                        size: 10, weight: .bold, design: .rounded)
                                                )
                                                .foregroundStyle(.tertiary)
                                            Spacer()
                                            if recurrenceInterval != "none" {
                                                Button {
                                                    withAnimation { recurrenceInterval = "none" }
                                                } label: {
                                                    Image(systemName: "xmark.circle.fill")
                                                        .foregroundStyle(.secondary)
                                                        .font(.system(size: 16))
                                                }
                                            }
                                        }

                                        ScrollView(.horizontal, showsIndicators: false) {
                                            HStack(spacing: 8) {
                                                ForEach(recurrenceOptions, id: \.self) { option in
                                                    ReminderChip(
                                                        title: NSLocalizedString(
                                                            "recurrence_\(option)", comment: ""),
                                                        isSelected: recurrenceInterval == option
                                                    ) {
                                                        withAnimation {
                                                            recurrenceInterval = option
                                                        }
                                                    }
                                                }
                                            }
                                        }
                                    }
                                    .padding(.top, 8)
                                    .transition(.opacity)
                                }
                            }
                        }
                        .padding(24)
                        .cardStyle()
                        .padding(.horizontal, 20)
                    }
                    .padding(.bottom, 120)
                }

                Button(action: addTask) {
                    Text(LocalizedStringKey("add_button"))
                        .font(.system(.headline, design: .rounded).weight(.bold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .foregroundStyle(.white)
                        .background(
                            title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                                ? Color.gray.opacity(0.2) : Color.Brand.primary
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                        .shadow(
                            color: title.isEmpty ? .clear : Color.Brand.primary.opacity(0.3),
                            radius: 10, y: 5)
                }
                .accessibilityIdentifier("saveTaskButton")
                .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                .padding(24)
            }
        }
        .alert(
            NSLocalizedString("subtask_detected_title", comment: ""),
            isPresented: $showSubtaskConfirmation
        ) {
            Button(NSLocalizedString("create_subtasks", comment: "")) {
                createTaskWithSubtasks()
            }
            Button(NSLocalizedString("keep_as_text", comment: ""), role: .cancel) {
                addTaskAsText()
            }
        } message: {
            Text(
                String(
                    format: NSLocalizedString("subtask_detected_message", comment: ""),
                    detectedSubtasks.count))
        }
    }

    private func addTask() {
        let input = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !input.isEmpty else { return }

        if let candidates = parser.detectSubtaskCandidates(input) {
            detectedSubtaskTitle = candidates.title
            detectedSubtasks = candidates.subtasks
            showSubtaskConfirmation = true
            return
        }

        addTaskAsText()
    }

    private func addTaskAsText() {
        let input = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !input.isEmpty else { return }

        let results = parser.parseComplexIntent(input)

        withAnimation {
            for result in results {
                let taskDate = result.date ?? (hasDueDate ? dueDate : nil)
                let taskCategory = result.category ?? category
                let taskDetails = result.details ?? (results.count == 1 ? details : "")
                let taskRecurrence =
                    result.recurrence ?? (recurrenceInterval == "none" ? nil : recurrenceInterval)

                let newTask = TaskItem(
                    title: result.title,
                    details: taskDetails,
                    dueDate: taskDate,
                    category: taskCategory,
                    reminder24h: results.count == 1 ? reminder24h : false,
                    reminder1h: results.count == 1 ? reminder1h : true,
                    reminderAtDeadline: results.count == 1 ? reminderAtDeadline : true,
                    recurrenceInterval: taskRecurrence
                )
                modelContext.insert(newTask)
                Task { await NotificationService.shared.scheduleReminders(for: newTask) }
            }
        }

        try? modelContext.save()
        WidgetCenter.shared.reloadAllTimelines()
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        dismiss()
    }

    private func createTaskWithSubtasks() {
        let taskDate = hasDueDate ? dueDate : nil
        let taskRecurrence = recurrenceInterval == "none" ? nil : recurrenceInterval

        let parent = TaskItem(
            title: detectedSubtaskTitle,
            details: details,
            dueDate: taskDate,
            category: category,
            reminder24h: reminder24h,
            reminder1h: reminder1h,
            reminderAtDeadline: reminderAtDeadline,
            recurrenceInterval: taskRecurrence
        )
        modelContext.insert(parent)

        for subtaskTitle in detectedSubtasks {
            let child = TaskItem(title: subtaskTitle, category: category)
            child.parentTask = parent
            modelContext.insert(child)
        }

        Task { await NotificationService.shared.scheduleReminders(for: parent) }

        try? modelContext.save()
        WidgetCenter.shared.reloadAllTimelines()
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        dismiss()
    }
}

struct ReminderChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 12, weight: .bold, design: .rounded))
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(isSelected ? Color.Brand.primary : Color.offWhite)
                .foregroundStyle(isSelected ? .white : Color.softText)
                .clipShape(Capsule())
                .overlay(
                    Capsule()
                        .stroke(isSelected ? Color.clear : Color.gray.opacity(0.1), lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
    }
}

struct CategoryChip: View {
    let category: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: category.categoryIcon)
                    .font(.system(size: 12, weight: .bold))
                Text(LocalizedStringKey(category.categoryLabel))
                    .font(.system(.subheadline, design: .rounded).weight(.bold))
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .foregroundStyle(isSelected ? .white : Color.primary)
            .background(
                isSelected ? category.categoryColor.opacity(0.85) : Color.cardBackground,
                in: Capsule()
            )
        }
        .buttonStyle(.plain)
    }
}
