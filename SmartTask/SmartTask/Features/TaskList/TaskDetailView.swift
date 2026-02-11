//
//  TaskDetailView.swift
//  SmartTask
//
//  Created by Edouard Belhomme on 22/01/2026.
//

import SwiftUI
import SwiftData
import WidgetKit

struct TaskDetailView: View {
    @Bindable var task: TaskItem
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) var dismiss
    
    @State private var newSubtaskTitle: String = ""
    
    let categories = ["Personal", "Work", "Shopping", "Health"]
    
    var body: some View {
        ZStack(alignment: .bottom) {
            Color.clear.adaptiveBackground().ignoresSafeArea()
            
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    
                    // --- HEADER ---
                    HStack {
                        Button {
                            dismiss()
                        } label: {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundStyle(Color.darkText)
                                .padding(10)
                                .background(Color.white)
                                .clipShape(Circle())
                                .shadow(color: .black.opacity(0.05), radius: 5)
                        }
                        
                        Spacer()
                        
                        Button {
                            modelContext.delete(task)
                            try? modelContext.save()
                            WidgetCenter.shared.reloadAllTimelines()
                            dismiss()
                        } label: {
                            Image(systemName: "trash")
                                .font(.system(size: 16))
                                .foregroundStyle(Color.red)
                                .padding(10)
                                .background(Color.white)
                                .clipShape(Circle())
                                .shadow(color: .black.opacity(0.05), radius: 5)
                        }
                    }
                    .padding(.top, 16)
                    
                    // --- TITRE ---
                    VStack(alignment: .leading, spacing: 8) {
                        Text(NSLocalizedString("title_field", comment: "").uppercased())
                            .font(.system(size: 10, weight: .bold, design: .rounded))
                            .foregroundStyle(.tertiary)
                        
                        TextField(LocalizedStringKey("task_title_placeholder"), text: $task.title, axis: .vertical)
                            .font(.system(size: 32, weight: .heavy, design: .rounded))
                            .foregroundStyle(Color.darkText)
                    }
                    
                    // --- CATÉGORIES ---
                    VStack(alignment: .leading, spacing: 12) {
                        Text(NSLocalizedString("category_section", comment: "").uppercased())
                            .font(.system(size: 10, weight: .bold, design: .rounded))
                            .foregroundStyle(.tertiary)
                        
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 10) {
                                ForEach(categories, id: \.self) { cat in
                                    CategoryChip(category: cat, isSelected: task.category == cat) {
                                        withAnimation { task.category = cat }
                                    }
                                }
                            }
                        }
                    }
                    
                    Divider()
                    
                    // --- DATE ---
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Label(NSLocalizedString("due_date_section", comment: "").uppercased(), systemImage: "calendar")
                                .font(.system(size: 10, weight: .bold, design: .rounded))
                                .foregroundStyle(.tertiary)
                            Spacer()
                            Toggle("", isOn: Binding(
                                get: { task.dueDate != nil },
                                set: { if $0 { task.dueDate = Date() } else { task.dueDate = nil } }
                            ))
                            .labelsHidden()
                            .tint(Color.Brand.primary)
                        }
                        
                        if task.dueDate != nil {
                            DatePicker(
                                "",
                                selection: Binding(
                                    get: { task.dueDate ?? Date() },
                                    set: { task.dueDate = $0 }
                                ),
                                displayedComponents: [.date, .hourAndMinute]
                            )
                            .datePickerStyle(.compact)
                            .padding(.vertical, 8)
                        }
                    }
                    
                    Divider()
                    
                    // --- NOTES ---
                    VStack(alignment: .leading, spacing: 12) {
                        Text(NSLocalizedString("notes_section", comment: "").uppercased())
                            .font(.system(size: 10, weight: .bold, design: .rounded))
                            .foregroundStyle(.tertiary)
                        
                        TextEditor(text: $task.details)
                            .frame(minHeight: 150)
                            .padding(12)
                            .scrollContentBackground(.hidden)
                            .background(Color.white)
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                            .shadow(color: .black.opacity(0.03), radius: 5)
                    }
                    
                    // --- SUBTASKS --- (only for root tasks)
                    if task.parentTask == nil {
                        Divider()
                        
                        VStack(alignment: .leading, spacing: 12) {
                            // Header with counter
                            let completedCount = task.subTasks.filter(\.isCompleted).count
                            HStack {
                                Label {
                                    Text(NSLocalizedString("subtasks_section", comment: "").uppercased())
                                } icon: {
                                    Image(systemName: "list.bullet.indent")
                                }
                                .font(.system(size: 10, weight: .bold, design: .rounded))
                                .foregroundStyle(.tertiary)
                                
                                if !task.subTasks.isEmpty {
                                    Text("\(completedCount)/\(task.subTasks.count)")
                                        .font(.system(size: 10, weight: .bold, design: .rounded))
                                        .foregroundStyle(Color.Brand.primary)
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 2)
                                        .background(Color.Brand.primary.opacity(0.1))
                                        .clipShape(Capsule())
                                }
                                
                                Spacer()
                            }
                            
                            // Subtask list
                            ForEach(task.subTasks.sorted { !$0.isCompleted && $1.isCompleted }) { subtask in
                                HStack(spacing: 12) {
                                    // Checkbox
                                    ZStack {
                                        Circle()
                                            .stroke(subtask.isCompleted ? Color.gray.opacity(0.5) : Color.Brand.primary.opacity(0.6), lineWidth: 1.5)
                                            .frame(width: 22, height: 22)
                                        
                                        if subtask.isCompleted {
                                            Circle()
                                                .fill(Color.gray)
                                                .frame(width: 14, height: 14)
                                            Image(systemName: "checkmark")
                                                .font(.system(size: 8, weight: .bold))
                                                .foregroundStyle(.white)
                                        }
                                    }
                                    .contentShape(Circle())
                                    .onTapGesture {
                                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                            TaskService.shared.toggleCompletion(subtask, in: modelContext)
                                        }
                                    }
                                    
                                    // Title
                                    Text(subtask.title)
                                        .font(.system(.body, design: .rounded))
                                        .strikethrough(subtask.isCompleted)
                                        .foregroundStyle(subtask.isCompleted ? .secondary : Color.darkText)
                                    
                                    Spacer()
                                    
                                    // Delete button
                                    Button {
                                        withAnimation {
                                            modelContext.delete(subtask)
                                            try? modelContext.save()
                                        }
                                    } label: {
                                        Image(systemName: "xmark.circle.fill")
                                            .font(.system(size: 16))
                                            .foregroundStyle(.tertiary)
                                    }
                                }
                                .padding(.vertical, 4)
                            }
                            
                            // Inline add subtask
                            HStack(spacing: 12) {
                                Circle()
                                    .stroke(Color.Brand.primary.opacity(0.3), style: StrokeStyle(lineWidth: 1.5, dash: [3, 3]))
                                    .frame(width: 22, height: 22)
                                
                                TextField(LocalizedStringKey("add_subtask_placeholder"), text: $newSubtaskTitle)
                                    .font(.system(.body, design: .rounded))
                                    .foregroundStyle(Color.darkText)
                                    .submitLabel(.done)
                                    .onSubmit {
                                        addSubtask()
                                    }
                                
                                if !newSubtaskTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                                    Button {
                                        addSubtask()
                                    } label: {
                                        Image(systemName: "plus.circle.fill")
                                            .font(.system(size: 22))
                                            .foregroundStyle(Color.Brand.primary)
                                    }
                                    .transition(.scale.combined(with: .opacity))
                                }
                            }
                            .padding(.vertical, 4)
                            .animation(.spring(response: 0.3), value: newSubtaskTitle)
                        }
                    }
                    
                    Spacer().frame(height: 120)
                }
                .padding(.horizontal, 24)
            }
            
            // --- ACTION BUTTON ---
            Button(action: {
                withAnimation {
                    let wasCompleted = task.isCompleted
                    TaskService.shared.toggleCompletion(task, in: modelContext)
                    if !wasCompleted {
                        NotificationService.shared.cancelReminders(for: task)
                        let generator = UINotificationFeedbackGenerator()
                        generator.notificationOccurred(.success)
                    } else {
                        NotificationService.shared.scheduleReminders(for: task)
                    }
                }
            }) {
                Text(task.isCompleted ? LocalizedStringKey("status_todo") : LocalizedStringKey("status_completed"))
                    .font(.system(.headline, design: .rounded).weight(.bold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                    .foregroundStyle(.white)
                    .background(task.isCompleted ? Color.softText : Color.Brand.primary)
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                    .shadow(color: (task.isCompleted ? Color.softText : Color.Brand.primary).opacity(0.3), radius: 10, y: 5)
            }
            .padding(24)
            .background(Color.clear.adaptiveBackground().ignoresSafeArea())
        }
        .navigationBarHidden(true)
    }
    
    private func addSubtask() {
        let trimmed = newSubtaskTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        
        let subtask = TaskItem(title: trimmed, category: task.category)
        subtask.parentTask = task
        modelContext.insert(subtask)
        
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            newSubtaskTitle = ""
        }
        
        try? modelContext.save()
    }
}
