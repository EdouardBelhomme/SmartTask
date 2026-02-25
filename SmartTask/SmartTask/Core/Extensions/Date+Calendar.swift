//
//  Date+Calendar.swift
//  SmartTask
//

import Foundation

extension Date {
    var startOfMonth: Date {
        let components = Calendar.current.dateComponents([.year, .month], from: self)
        return Calendar.current.date(from: components) ?? self
    }

    var endOfMonth: Date {
        var components = DateComponents()
        components.month = 1
        components.day = -1
        return Calendar.current.date(byAdding: components, to: startOfMonth) ?? self
    }

    var startOfDay: Date {
        Calendar.current.startOfDay(for: self)
    }

    var startOfWeek: Date {
        let components = Calendar.current.dateComponents(
            [.yearForWeekOfYear, .weekOfYear], from: self)
        return Calendar.current.date(from: components) ?? self
    }

    func daysInWeek() -> [Date] {
        let start = startOfWeek
        return (0..<7).compactMap { day -> Date? in
            Calendar.current.date(byAdding: .day, value: day, to: start)
        }
    }

    func daysInMonth() -> [Date] {
        guard let range = Calendar.current.range(of: .day, in: .month, for: self) else { return [] }
        let start = startOfMonth
        return range.compactMap { day -> Date? in
            Calendar.current.date(byAdding: .day, value: day - 1, to: start)
        }
    }

    var weekday: Int {
        Calendar.current.component(.weekday, from: self)
    }

    var isToday: Bool {
        Calendar.current.isDateInToday(self)
    }

    func isSameDay(as other: Date) -> Bool {
        Calendar.current.isDate(self, inSameDayAs: other)
    }
}
