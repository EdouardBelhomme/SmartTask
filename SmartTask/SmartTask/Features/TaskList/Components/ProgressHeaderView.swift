//
//  ProgressHeaderView.swift
//  SmartTask
//
//  Created by Edouard Belhomme on 17/02/2026.
//

import SwiftData
import SwiftUI

struct ProgressHeaderView: View {
    @Query private var tasks: [TaskItem]

    init(filter: String) {
        if filter == "All" {
            _tasks = Query(sort: \TaskItem.createdAt, order: .reverse)
        } else {
            _tasks = Query(
                filter: #Predicate<TaskItem> { $0.category == filter }, sort: \TaskItem.createdAt,
                order: .reverse)
        }
    }

    var body: some View {
        HStack(alignment: .top) {
            let rootTasks = tasks.filter { $0.parentTask == nil }
            let count = rootTasks.filter { !$0.isCompleted }.count

            VStack(alignment: .leading, spacing: 0) {
                Text("\(count)")
                    .font(.system(size: 36, weight: .heavy, design: .rounded))
                    .foregroundStyle(Color.Brand.primary)
                    .contentTransition(.numericText())

                Text(
                    count == 0
                        ? LocalizedStringKey("all_done_summary")
                        : LocalizedStringKey("tasks_remaining_summary")
                )
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.secondary)
            }

            Spacer()

            NavigationLink(destination: CompletedTasksView()) {
                VStack(alignment: .trailing, spacing: 4) {

                    HStack(spacing: 4) {
                        Text(LocalizedStringKey("history_button"))
                            .font(.system(.subheadline, design: .rounded).weight(.semibold))
                        Image(systemName: "chevron.right")
                            .font(.system(.caption2, design: .rounded).weight(.bold))
                    }
                    .foregroundStyle(.secondary)

                    ZStack {
                        Circle()
                            .stroke(Color.Brand.personal.opacity(0.1), lineWidth: 5)
                            .background(Circle().fill(Color.clear))

                        let completed = tasks.filter { $0.isCompleted }.count
                        let total = tasks.count
                        let progress = total > 0 ? Double(completed) / Double(total) : 0.0

                        Circle()
                            .trim(from: 0, to: progress)
                            .stroke(
                                Color.Brand.primary,
                                style: StrokeStyle(lineWidth: 5, lineCap: .round)
                            )
                            .rotationEffect(.degrees(-90))
                            .animation(
                                .spring(response: 0.6, dampingFraction: 0.8), value: progress)

                        if progress == 1.0 && total > 0 {
                            Image(systemName: "star.fill")
                                .font(.system(size: 14))
                                .foregroundStyle(Color.Brand.primary)
                                .transition(.scale.combined(with: .opacity))
                        }
                    }
                    .frame(width: 44, height: 44)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .padding(.vertical, 16)
        .padding(.horizontal, 16)
        .background(Color.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 5)
        .padding(.horizontal, 20)
        .padding(.vertical, 8)
    }
}
