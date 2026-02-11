//
//  TaskCard.swift
//  SmartTask
//
//  Created by Edouard Belhomme on 28/01/2026.
//

import SwiftUI

struct TaskCard: View {
    let task: TaskItem
    var onToggle: () -> Void
    
    var body: some View {
        HStack(spacing: 0) {
            // 1. Colored Strip (Left Border) indicates context
            Rectangle()
                .fill(task.isCompleted ? .gray : contextColor)
                .frame(width: 6)
            
            HStack(spacing: 16) {
                // 2. Custom Checkbox
                ZStack {
                    Circle()
                        .stroke(task.isCompleted ? .gray.opacity(0.5) : contextColor.opacity(0.8), lineWidth: 2)
                        .frame(width: 26, height: 26)
                    
                    if task.isCompleted {
                        Circle()
                            .fill(.gray)
                            .frame(width: 18, height: 18)
                        Image(systemName: "checkmark")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundStyle(.white)
                    }
                }
                .contentShape(Circle())
                .onTapGesture {
                    onToggle()
                }
                
                // 3. Content
                VStack(alignment: .leading, spacing: 4) {
                    Text(task.title)
                        .font(.system(.body, design: .rounded).weight(.semibold))
                        .strikethrough(task.isCompleted)
                        .foregroundStyle(task.isCompleted ? .secondary : Color.darkText)
                        .lineLimit(2)
                    
                    if !task.details.isEmpty {
                        Text(task.details)
                            .font(.system(.caption, design: .rounded))
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                    
                    HStack(spacing: 8) {
                        // Priority indicator if relevant
                        if task.priority > 0 {
                            Image(systemName: "exclamationmark.circle.fill")
                                .foregroundStyle(priorityColor)
                                .font(.caption2)
                        }
                        
                        // Recurrence indicator
                        if task.recurrenceInterval != nil {
                            Image(systemName: "arrow.trianglehead.2.counterclockwise.rotate.90")
                                .foregroundStyle(task.isCompleted ? .gray : contextColor)
                                .font(.system(size: 10, weight: .semibold))
                        }
                        
                        // Subtask counter badge
                        if !task.subTasks.isEmpty {
                            let done = task.subTasks.filter(\.isCompleted).count
                            HStack(spacing: 2) {
                                Image(systemName: "list.bullet.indent")
                                    .font(.system(size: 8, weight: .semibold))
                                Text("\(done)/\(task.subTasks.count)")
                            }
                            .font(.system(size: 10, weight: .bold, design: .rounded))
                            .foregroundStyle(task.isCompleted ? .gray : contextColor.opacity(0.8))
                            .padding(.horizontal, 5)
                            .padding(.vertical, 2)
                            .background(contextColor.opacity(0.1))
                            .clipShape(Capsule())
                        }
                        
                        // Category Label (Uppercased)
                        Text(task.category.uppercased())
                            .font(.system(size: 10, weight: .bold, design: .rounded))
                            .foregroundStyle(task.isCompleted ? .gray : contextColor)
                        
                        if let dueDate = task.dueDate {
                            Text("•")
                                .foregroundStyle(.secondary)
                                .font(.caption2)
                            
                            HStack(spacing: 4) {
                                Image(systemName: "calendar")
                                    .font(.system(size: 10))
                                Text(dueDate, format: .dateTime.day().month(.abbreviated))
                            }
                            .font(.system(size: 11, weight: .medium, design: .rounded))
                            .foregroundStyle(isOverdue(dueDate) && !task.isCompleted ? .red : .secondary)
                        }
                    }
                }
                
                Spacer()
            }
            .padding(.vertical, 16)
            .padding(.horizontal, 16)
        }
        .cardStyle()
        .padding(.horizontal, 20)
    }
    
    private var contextColor: Color {
        switch task.category.lowercased() {
        case "work": return Color.Brand.work
        case "personal": return Color.Brand.personal
        case "shopping": return Color.Brand.shopping
        case "health": return Color.Brand.health
        default: return Color.Brand.primary
        }
    }
    
    private var priorityColor: Color {
        switch task.priority {
        case 3: return .red
        case 2: return .orange
        default: return .blue
        }
    }
    
    private func isOverdue(_ date: Date) -> Bool {
        return date < Calendar.current.startOfDay(for: Date())
    }
}
