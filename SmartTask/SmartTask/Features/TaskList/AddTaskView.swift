//
//  AddTaskView.swift
//  SmartTask
//
//  Created by Edouard Belhomme on 22/01/2026.
//

import SwiftUI
import SwiftData
import WidgetKit

struct AddTaskView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var title: String = ""
    @State private var details: String = ""
    @State private var dueDate: Date = Date()
    @State private var hasDueDate: Bool = false
    @State private var category: String = "Personal"
    
    // Reminders
    @State private var reminder24h: Bool = false
    @State private var reminder1h: Bool = true
    @State private var reminderAtDeadline: Bool = true
    
    // Recurrence
    @State private var recurrenceInterval: String = "none"
    private let recurrenceOptions = ["daily", "weekly", "monthly", "yearly"]
    
    // Animation triggers
    @State private var datePulse: Bool = false
    @State private var categoryPulse: Bool = false
    
    private let parser = NLPParser()
    let categories = ["Personal", "Work", "Shopping", "Health"]
    
    var body: some View {
        ZStack(alignment: .bottom) {
            Color.clear.adaptiveBackground().ignoresSafeArea()
            
            VStack(alignment: .leading, spacing: 0) {
                // --- HEADER ---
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
                        // --- INPUT CARD ---
                        VStack(alignment: .leading, spacing: 20) {
                            
                            // Champ Titre
                            VStack(alignment: .leading, spacing: 8) {
                                Text(LocalizedStringKey("task_title_label"))
                                    .font(.system(size: 10, weight: .bold, design: .rounded))
                                    .foregroundStyle(.tertiary)
                                
                                TextField(LocalizedStringKey("task_title_placeholder"), text: $title, axis: .vertical)
                                    .font(.system(.title3, design: .rounded).weight(.semibold))
                                    .foregroundStyle(Color.darkText)
                                    .onChange(of: title) { _, newValue in
                                        guard !newValue.isEmpty else { return }
                                        
                                        // Reactive NLP Parsing
                                        let results = parser.parseComplexIntent(newValue)
                                        if let result = results.first {
                                            // Update Date
                                            if let detectedDate = result.date {
                                                if !hasDueDate || abs(detectedDate.timeIntervalSince(dueDate)) > 60 {
                                                    withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
                                                        dueDate = detectedDate
                                                        hasDueDate = true
                                                        datePulse = true
                                                    }
                                                    // Reset pulse
                                                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                                                        datePulse = false
                                                    }
                                                }
                                            }
                                            
                                            // Update Category
                                            if let detectedCategory = result.category, detectedCategory != category {
                                                withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
                                                    category = detectedCategory
                                                    categoryPulse = true
                                                }
                                                // Reset pulse
                                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                                                    categoryPulse = false
                                                }
                                            }
                                            
                                            // Update Recurrence (check all results since recurrence may be in any segment)
                                            let detectedRecurrence = results.compactMap(\.recurrence).first
                                            if let detectedRecurrence, detectedRecurrence != recurrenceInterval {
                                                withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
                                                    recurrenceInterval = detectedRecurrence
                                                    // Auto-enable due date if recurrence detected but no date set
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
                                            
                                            // Update Details (Reactive: updates as you type)
                                            if let detectedDetails = result.details {
                                                withAnimation {
                                                    details = detectedDetails
                                                }
                                            }
                                        }
                                    }
                            }
                            
                            Divider()
                            
                            // Champ Détails
                            VStack(alignment: .leading, spacing: 8) {
                                Text(LocalizedStringKey("notes_section"))
                                    .font(.system(size: 10, weight: .bold, design: .rounded))
                                    .foregroundStyle(.tertiary)
                                
                                TextField(LocalizedStringKey("notes_placeholder"), text: $details, axis: .vertical)
                                    .font(.system(.body, design: .rounded))
                                    .foregroundStyle(Color.darkText)
                            }
                            
                            Divider()
                            
                            // Catégories
                            VStack(alignment: .leading, spacing: 12) {
                                Text(LocalizedStringKey("category_section"))
                                    .font(.system(size: 10, weight: .bold, design: .rounded))
                                    .foregroundStyle(.tertiary)
                                
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 10) {
                                        ForEach(categories, id: \.self) { cat in
                                            CategoryChip(category: cat, isSelected: category == cat) {
                                                withAnimation { category = cat }
                                            }
                                            .scaleEffect((categoryPulse && category == cat) ? 1.1 : 1.0)
                                            .animation(.spring(response: 0.3, dampingFraction: 0.5), value: categoryPulse)
                                        }
                                    }
                                }
                            }
                            
                            Divider()
                            
                            // Date Toggle
                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    Label(LocalizedStringKey("due_date_section"), systemImage: "calendar")
                                        .font(.system(size: 10, weight: .bold, design: .rounded))
                                        .foregroundStyle(.tertiary)
                                    Spacer()
                                    Toggle("", isOn: $hasDueDate)
                                        .labelsHidden()
                                        .tint(Color.Brand.primary)
                                        .scaleEffect(datePulse ? 1.1 : 1.0)
                                        .animation(.spring(response: 0.3, dampingFraction: 0.5), value: datePulse)
                                }
                                
                                if hasDueDate {
                                    DatePicker("", selection: $dueDate, displayedComponents: [.date, .hourAndMinute])
                                        .datePickerStyle(.compact)
                                        .labelsHidden()
                                        .transition(.move(edge: .top).combined(with: .opacity))
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 8)
                                                .stroke(Color.Brand.primary.opacity(datePulse ? 0.5 : 0), lineWidth: 2)
                                                .scaleEffect(datePulse ? 1.05 : 1.0)
                                                .opacity(datePulse ? 1 : 0)
                                        )
                                        .animation(.default, value: datePulse)
                                    
                                    // Reminder Selection
                                    VStack(alignment: .leading, spacing: 10) {
                                        Text(LocalizedStringKey("reminders_section"))
                                            .font(.system(size: 10, weight: .bold, design: .rounded))
                                            .foregroundStyle(.tertiary)
                                        
                                        HStack(spacing: 8) {
                                            ReminderChip(title: "24h", isSelected: reminder24h) { reminder24h.toggle() }
                                            ReminderChip(title: "1h", isSelected: reminder1h) { reminder1h.toggle() }
                                            ReminderChip(title: String(localized: "reminder_deadline"), isSelected: reminderAtDeadline) { reminderAtDeadline.toggle() }
                                        }
                                    }
                                    .padding(.top, 8)
                                    .transition(.opacity)
                                    
                                    // Recurrence Selection
                                    VStack(alignment: .leading, spacing: 10) {
                                        HStack {
                                            Text(LocalizedStringKey("recurrence_section"))
                                                .font(.system(size: 10, weight: .bold, design: .rounded))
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
                                                        title: NSLocalizedString("recurrence_\(option)", comment: ""),
                                                        isSelected: recurrenceInterval == option
                                                    ) {
                                                        withAnimation { recurrenceInterval = option }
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
                
                // --- ADD BUTTON ---
                Button(action: addTask) {
                    Text(LocalizedStringKey("add_button"))
                        .font(.system(.headline, design: .rounded).weight(.bold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .foregroundStyle(.white)
                        .background(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? Color.gray.opacity(0.2) : Color.Brand.primary)
                        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                        .shadow(color: title.isEmpty ? .clear : Color.Brand.primary.opacity(0.3), radius: 10, y: 5)
                }
                .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                .padding(24)
            }
        }
    }
    
    private func addTask() {
        let input = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !input.isEmpty else { return }
        
        // Parse the complex intent to handle multiple tasks
        let results = parser.parseComplexIntent(input)
        
        withAnimation {
            for result in results {
                // If we have multiple results, each might have its own date/category/details
                // If they don't, we fallback to the UI state
                let taskDate = result.date ?? (hasDueDate ? dueDate : nil)
                let taskCategory = result.category ?? category
                
                // For details: if the parser extracted specific details for this segment, use them.
                // Otherwise, if there's only one result, use the UI's details field.
                let taskDetails = result.details ?? (results.count == 1 ? details : "")
                
                let taskRecurrence = result.recurrence ?? (recurrenceInterval == "none" ? nil : recurrenceInterval)
                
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
                
                // Schedule notifications
                NotificationService.shared.scheduleReminders(for: newTask)
            }
        }
        
        try? modelContext.save()
        WidgetCenter.shared.reloadAllTimelines()
        
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
        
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
            Text(LocalizedStringKey(category.categoryLabel))
                .font(.system(.caption, design: .rounded).weight(.bold))
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(isSelected ? category.categoryColor : Color.offWhite)
                .foregroundStyle(isSelected ? .white : Color.softText)
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}
