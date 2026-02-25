//
//  CalendarMainView.swift
//  SmartTask
//

import SwiftData
import SwiftUI

enum CalendarViewType: String, CaseIterable, Identifiable {
    case day = "Day"
    case week = "Week"
    case month = "Month"
    case year = "Year"
    var id: String { self.rawValue }
}

struct CalendarMainView: View {
    @State private var currentViewType: CalendarViewType = .month
    @Namespace private var glassNamespace

    var body: some View {
        VStack(spacing: 0) {
            headerSection
            contentRouter
        }
        .toolbar(.hidden, for: .navigationBar)
    }

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(LocalizedStringKey("tab_calendar"))
                .font(.system(size: 34, weight: .black, design: .rounded))
                .foregroundStyle(Color.primary)

            GlassEffectContainer(spacing: 0) {
                Picker("", selection: $currentViewType) {
                    ForEach(CalendarViewType.allCases) { type in
                        Text(LocalizedStringKey(type.rawValue.lowercased()))
                            .tag(type)
                    }
                }
                .pickerStyle(.segmented)
                .glassEffectID("calendarPicker", in: glassNamespace)
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 16)
        .padding(.bottom, 8)
    }

    @ViewBuilder
    private var contentRouter: some View {
        let transition = AnyTransition.opacity.combined(with: .scale(scale: 0.95))
        ZStack {
            switch currentViewType {
            case .day:
                DayView().transition(transition)
            case .week:
                WeekView().transition(transition)
            case .month:
                MonthView().transition(transition)
            case .year:
                YearView().transition(transition)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview {
    CalendarMainView()
        .modelContainer(for: TaskItem.self, inMemory: true)
}
