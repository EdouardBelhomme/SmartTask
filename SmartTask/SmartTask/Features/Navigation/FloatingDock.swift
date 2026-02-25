//
//  FloatingDock.swift
//  SmartTask
//

import SwiftUI

struct FloatingDock: View {
    @Binding var selectedTab: NavigationTab
    @Binding var showingAddTask: Bool

    var body: some View {
        ZStack {
            HStack(spacing: 0) {
                Button {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        selectedTab = .tasks
                    }
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: "checklist")
                            .font(
                                .system(size: 20, weight: selectedTab == .tasks ? .bold : .regular))
                        Text(LocalizedStringKey("tab_tasks"))
                            .font(
                                .system(
                                    size: 10, weight: selectedTab == .tasks ? .bold : .regular,
                                    design: .rounded))
                    }
                    .foregroundStyle(selectedTab == .tasks ? Color.Brand.primary : .secondary)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .contentShape(Rectangle())
                }
                .accessibilityIdentifier("tasksDockButton")

                Spacer().frame(width: 72)

                Button {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        selectedTab = .calendar
                    }
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: "calendar")
                            .font(
                                .system(
                                    size: 20, weight: selectedTab == .calendar ? .bold : .regular))
                        Text(LocalizedStringKey("tab_calendar"))
                            .font(
                                .system(
                                    size: 10, weight: selectedTab == .calendar ? .bold : .regular,
                                    design: .rounded))
                    }
                    .foregroundStyle(selectedTab == .calendar ? Color.Brand.primary : .secondary)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .contentShape(Rectangle())
                }
                .accessibilityIdentifier("calendarDockButton")
            }
            .padding(.horizontal, 8)
            .frame(height: 70)
            .glassEffect(.regular, in: .rect(cornerRadius: 35, style: .continuous))

            Button {
                showingAddTask = true
            } label: {
                Image(systemName: "plus")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 56, height: 56)
                    .background(Color.Brand.primary)
                    .clipShape(Circle())
                    .shadow(color: Color.Brand.primary.opacity(0.4), radius: 8, x: 0, y: 4)
            }
            .offset(y: -16)
            .accessibilityIdentifier("addTaskDockButton")
        }
        .padding(.horizontal, 40)
        .padding(.bottom, 20)
    }
}

enum NavigationTab {
    case tasks
    case calendar
}

#Preview {
    ZStack {
        Color.gray.opacity(0.2).ignoresSafeArea()
        VStack {
            Spacer()
            FloatingDock(selectedTab: .constant(.tasks), showingAddTask: .constant(false))
        }
    }
}
