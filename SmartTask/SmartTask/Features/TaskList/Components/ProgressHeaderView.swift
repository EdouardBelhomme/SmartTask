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
        let rootTasks = tasks.filter { $0.parentTask == nil }
        let count = rootTasks.filter { !$0.isCompleted }.count
        let completed = tasks.filter { $0.isCompleted }.count
        let total = tasks.count
        let progress = total > 0 ? Double(completed) / Double(total) : 0.0

        HStack(alignment: .center, spacing: 14) {
            HStack(spacing: 8) {
                ZStack {
                    Circle()
                        .stroke(Color.secondary.opacity(0.15), lineWidth: 4)

                    Circle()
                        .trim(from: 0, to: progress)
                        .stroke(
                            Color.Brand.primary,
                            style: StrokeStyle(lineWidth: 4, lineCap: .round)
                        )
                        .rotationEffect(.degrees(-90))
                        .animation(.spring(response: 0.6, dampingFraction: 0.8), value: progress)

                    if progress == 1.0 && total > 0 {
                        Image(systemName: "checkmark")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundStyle(Color.Brand.primary)
                            .transition(.scale.combined(with: .opacity))
                    }
                }
                .frame(width: 28, height: 28)

                Text("\(count)")
                    .font(.system(size: 36, weight: .heavy, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(Color.Brand.primary)
                    .contentTransition(.numericText())
                    .lineLimit(1)
            }
            .frame(minWidth: 60, alignment: .leading)

            VStack(alignment: .leading, spacing: 0) {
                Text(
                    count == 0
                        ? LocalizedStringKey("all_done_summary")
                        : LocalizedStringKey("tasks_remaining_summary")
                )
                .font(.caption2.weight(.semibold))
                .foregroundStyle(.secondary)
                .textCase(.uppercase)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .allowsTightening(true)
            }

            Spacer(minLength: 8)

            HistoryPillButton()
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 14)
        .background(Color.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .shadow(color: Color.black.opacity(0.04), radius: 8, x: 0, y: 4)
        .padding(.horizontal, 20)
        .padding(.vertical, 8)
    }
}
