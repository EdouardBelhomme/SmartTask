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
                    
                    Spacer().frame(height: 120)
                }
                .padding(.horizontal, 24)
            }
            
            // --- ACTION BUTTON ---
            Button(action: {
                withAnimation {
                    if !task.isCompleted {
                        TaskService.shared.completeTask(task, in: modelContext)
                    } else {
                        task.isCompleted = false
                        try? modelContext.save()
                    }
                    WidgetCenter.shared.reloadAllTimelines()
                    if task.isCompleted {
                        let generator = UINotificationFeedbackGenerator()
                        generator.notificationOccurred(.success)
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
}
