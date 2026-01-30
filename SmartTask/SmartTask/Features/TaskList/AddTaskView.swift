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
    @State private var parsedTasks: [ParsedTask] = []
    
    private let parser = NLPParser()
    let categories = ["Personal", "Work", "Shopping", "Health"]
    
    var body: some View {
        ZStack(alignment: .bottom) {
            Color.offWhite.ignoresSafeArea()
            
            VStack(alignment: .leading, spacing: 0) {
                // --- HEADER ---
                HStack {
                    Text(NSLocalizedString("new_task_title", comment: ""))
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
                            .background(Color.white)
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
                                Text(NSLocalizedString("task_title_label", comment: ""))
                                    .font(.system(size: 10, weight: .bold, design: .rounded))
                                    .foregroundStyle(.tertiary)
                                
                                TextField(NSLocalizedString("task_title_placeholder", comment: ""), text: $title, axis: .vertical)
                                    .font(.system(.title3, design: .rounded).weight(.semibold))
                                    .foregroundStyle(Color.darkText)
                                    .onChange(of: title) { _, newValue in
                                        if !newValue.isEmpty {
                                            parsedTasks = parser.parseComplexIntent(newValue)
                                        } else {
                                            parsedTasks = []
                                        }
                                    }
                            }
                            
                            if !parsedTasks.isEmpty {
                                VStack(alignment: .leading, spacing: 10) {
                                    ForEach(0..<parsedTasks.count, id: \.self) { index in
                                        let parsed = parsedTasks[index]
                                        HStack(spacing: 10) {
                                            if let date = parsed.date {
                                                HStack(spacing: 4) {
                                                    Image(systemName: "calendar")
                                                    Text(date, format: .dateTime.day().month().hour().minute())
                                                }
                                                .font(.system(size: 10, weight: .bold, design: .rounded))
                                                .padding(.horizontal, 8)
                                                .padding(.vertical, 4)
                                                .background(Color.Brand.primary.opacity(0.1))
                                                .foregroundStyle(Color.Brand.primary)
                                                .clipShape(Capsule())
                                            }
                                            
                                            if let cat = parsed.category {
                                                HStack(spacing: 4) {
                                                    Image(systemName: "tag.fill")
                                                    Text(NSLocalizedString(cat.categoryLabel, comment: ""))
                                                }
                                                .font(.system(size: 10, weight: .bold, design: .rounded))
                                                .padding(.horizontal, 8)
                                                .padding(.vertical, 4)
                                                .background(cat.categoryColor.opacity(0.1))
                                                .foregroundStyle(cat.categoryColor)
                                                .clipShape(Capsule())
                                            }
                                            
                                            Text(parsed.title)
                                                .font(.system(size: 12, weight: .medium, design: .rounded))
                                                .foregroundStyle(.secondary)
                                                .lineLimit(1)
                                        }
                                    }
                                }
                                .padding(.top, 4)
                                .transition(.move(edge: .top).combined(with: .opacity))
                            }
                            
                            Divider()
                            
                            // Champ Détails
                            VStack(alignment: .leading, spacing: 8) {
                                Text(NSLocalizedString("notes_section", comment: ""))
                                    .font(.system(size: 10, weight: .bold, design: .rounded))
                                    .foregroundStyle(.tertiary)
                                
                                TextField(NSLocalizedString("notes_placeholder", comment: ""), text: $details, axis: .vertical)
                                    .font(.system(.body, design: .rounded))
                                    .foregroundStyle(Color.darkText)
                            }
                            
                            Divider()
                            
                            // Catégories
                            VStack(alignment: .leading, spacing: 12) {
                                Text(NSLocalizedString("category_section", comment: ""))
                                    .font(.system(size: 10, weight: .bold, design: .rounded))
                                    .foregroundStyle(.tertiary)
                                
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 10) {
                                        ForEach(categories, id: \.self) { cat in
                                            CategoryChip(category: cat, isSelected: category == cat) {
                                                withAnimation { category = cat }
                                            }
                                        }
                                    }
                                }
                            }
                            
                            Divider()
                            
                            // Date Toggle
                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    Label(NSLocalizedString("due_date_section", comment: ""), systemImage: "calendar")
                                        .font(.system(size: 10, weight: .bold, design: .rounded))
                                        .foregroundStyle(.tertiary)
                                    Spacer()
                                    Toggle("", isOn: $hasDueDate)
                                        .labelsHidden()
                                        .tint(Color.Brand.primary)
                                }
                                
                                if hasDueDate {
                                    DatePicker("", selection: $dueDate, displayedComponents: [.date, .hourAndMinute])
                                        .datePickerStyle(.compact)
                                        .labelsHidden()
                                        .transition(.move(edge: .top).combined(with: .opacity))
                                }
                            }
                        }
                        .padding(24)
                        .background(Color.white)
                        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                        .shadow(color: Color.black.opacity(0.04), radius: 15, x: 0, y: 10)
                        .padding(.horizontal, 20)
                    }
                    .padding(.bottom, 120)
                }
                
                // --- ADD BUTTON ---
                Button(action: addTask) {
                    Text(NSLocalizedString("add_button", comment: ""))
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
        
        let results = parser.parseComplexIntent(input)
        
        withAnimation {
            for result in results {
                let finalDate = hasDueDate ? dueDate : result.date
                let finalCategory = (category != "Personal") ? category : (result.category ?? "Personal")
                
                let newTask = TaskItem(
                    title: result.title,
                    details: result.details ?? details,
                    dueDate: finalDate,
                    category: finalCategory
                )
                modelContext.insert(newTask)
            }
        }
        
        try? modelContext.save()
        WidgetCenter.shared.reloadAllTimelines()
        
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
        
        dismiss()
    }
}

struct CategoryChip: View {
    let category: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(NSLocalizedString(category.categoryLabel, comment: ""))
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