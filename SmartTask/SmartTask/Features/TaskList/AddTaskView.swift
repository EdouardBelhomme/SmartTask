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
    
    // Animation triggers
    @State private var datePulse: Bool = false
    @State private var categoryPulse: Bool = false
    
    private let parser = NLPParser()
    let categories = ["Personal", "Work", "Shopping", "Health"]
    
    var body: some View {
        ZStack(alignment: .bottom) {
            Color.offWhite.ignoresSafeArea()
            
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
        
        // Use the parser to get the CLEAN title (stripping the date text)
        // But use our STATE variables for the actual metadata, as they might have been manually edited
        let results = parser.parseComplexIntent(input)
        let cleanTitle = results.first?.title ?? input
        
        withAnimation {
            let finalDate = hasDueDate ? dueDate : nil
            
            let newTask = TaskItem(
                title: cleanTitle,
                details: details,
                dueDate: finalDate,
                category: category
            )
            modelContext.insert(newTask)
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
