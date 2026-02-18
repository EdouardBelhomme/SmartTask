import SwiftUI

struct HistoryPillButton: View {
    var body: some View {
        NavigationLink(destination: CompletedTasksView()) {
            Label(
                title: {
                    Text(LocalizedStringKey("history_button"))
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                },
                icon: { Image(systemName: "clock.arrow.circlepath") }
            )
            .font(.caption.weight(.semibold))
            .foregroundStyle(Color.Brand.primary)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(Color.Brand.primary.opacity(0.1))
            .clipShape(Capsule())
        }
        .buttonStyle(.plain)
        .layoutPriority(-1)
        .accessibilityLabel(Text(LocalizedStringKey("history_button")))
        .accessibilityHint(Text(LocalizedStringKey("history_title")))
    }
}
