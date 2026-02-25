import SwiftUI

struct HistoryPillButton: View {
    var body: some View {
        NavigationLink(destination: CompletedTasksView()) {
            HStack(spacing: 4) {
                Image(systemName: "clock.arrow.circlepath")
                Text(LocalizedStringKey("history_button"))
                    .lineLimit(1)
                    .fixedSize(horizontal: true, vertical: false)
            }
            .font(.caption2.weight(.semibold))
            .foregroundStyle(.secondary)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .contentShape(Capsule())
            .overlay(
                Capsule().stroke(Color.secondary.opacity(0.3), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
        .layoutPriority(1)
        .accessibilityLabel(Text(LocalizedStringKey("history_button")))
        .accessibilityHint(Text(LocalizedStringKey("history_title")))
    }
}
