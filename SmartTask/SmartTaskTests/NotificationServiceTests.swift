//
//  NotificationServiceTests.swift
//  SmartTaskTests
//
//  Created by Edouard Belhomme on 16/02/2026.
//

import Foundation
import Testing
import UserNotifications

@testable import SmartTask

@MainActor
struct NotificationServiceTests {

    @Test
    func notification_schedule_logic() async throws {
        let center = UNUserNotificationCenter.current()
        let service = NotificationService.shared

        center.removeAllPendingNotificationRequests()

        // Request authorization so that add() actually stores the notification
        _ = try await center.requestAuthorization(options: [.alert, .sound, .badge])

        let dueIn2h = Date().addingTimeInterval(7200)
        let task = TaskItem(title: "Test Notif", dueDate: dueIn2h)
        task.reminder1h = true  // Should trigger
        task.reminder24h = true  // Should NOT trigger (too late)

        await service.scheduleReminders(for: task)

        let requests = await center.pendingNotificationRequests()

        let taskRequests = requests.filter { $0.identifier.contains(task.id.uuidString) }

        #expect(taskRequests.count >= 1)

        if let req = taskRequests.first(where: { $0.identifier.contains("1h") }) {
            #expect(req.content.title == "Test Notif")
            if let trigger = req.trigger as? UNCalendarNotificationTrigger {
                #expect(trigger.nextTriggerDate() != nil)
                #expect(trigger.nextTriggerDate()! > Date())
            }
        }
    }

    @Test
    func notification_cancel_on_complete() async throws {
        let center = UNUserNotificationCenter.current()
        let service = NotificationService.shared

        let task = TaskItem(title: "Cancel Me", dueDate: Date().addingTimeInterval(3600))
        task.reminderAtDeadline = true

        await service.scheduleReminders(for: task)
        var requests = await center.pendingNotificationRequests()
        _ = requests.contains { $0.identifier.contains(task.id.uuidString) }

        service.cancelReminders(for: task)

        requests = await center.pendingNotificationRequests()
        let stillHasIt = requests.contains { $0.identifier.contains(task.id.uuidString) }

        #expect(!stillHasIt)
    }
}
