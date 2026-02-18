//
//  NotificationService.swift
//  SmartTask
//
//  Created by Edouard Belhomme on 28/01/2026.
//

import Foundation
import SwiftData
import UserNotifications
import WidgetKit

/// Service managing local push notifications.
/// Handles permission requests, scheduling logic (24h/1h/deadline), and context-aware alerts.
class NotificationService: NSObject, UNUserNotificationCenterDelegate {
    static let shared = NotificationService()

    private override init() {
        super.init()
        UNUserNotificationCenter.current().delegate = self
        registerActions()
    }

    private func registerActions() {
        let completeAction = UNNotificationAction(
            identifier: "COMPLETE_ACTION",
            title: NSLocalizedString("complete_button", comment: ""),
            options: [.foreground]
        )

        let category = UNNotificationCategory(
            identifier: "TASK_REMINDER",
            actions: [completeAction],
            intentIdentifiers: [],
            options: []
        )

        UNUserNotificationCenter.current().setNotificationCategories([category])
    }

    /// Requests user authorization for local notifications.
    ///
    /// - Parameter completion: Closure called with the boolean result (granted/denied).
    func requestPermission(completion: @escaping @Sendable (Bool) -> Void = { _ in }) {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) {
            granted, error in
            DispatchQueue.main.async {
                if granted {
                    print("Notification permission granted.")
                } else if let error = error {
                    print("Notification permission error: \(error.localizedDescription)")
                }
                completion(granted)
            }
        }
    }

    /// Schedules all applicable reminders for a specific task.
    /// Does nothing if the task is completed or has no due date.
    ///
    /// - Parameter task: The task item to schedule notifications for.
    /// - Parameter task: The task item to schedule notifications for.
    func scheduleReminders(for task: TaskItem) async {
        cancelReminders(for: task)

        guard let dueDate = task.dueDate, !task.isCompleted else { return }

        let reminders = [
            (task.reminder24h, -86400.0, "24h"),
            (task.reminder1h, -3600.0, "1h"),
            (task.reminderAtDeadline, 0.0, "now"),
        ]

        for (enabled, interval, idSuffix) in reminders {
            guard enabled else { continue }

            let triggerDate = dueDate.addingTimeInterval(interval)
            guard triggerDate > Date() else { continue }

            let content = UNMutableNotificationContent()
            content.title = task.title

            if interval == 0 {
                content.body = NSLocalizedString("notification_deadline_now", comment: "")
            } else {
                let timeStr = idSuffix == "24h" ? "24h" : "1h"
                content.body = String(
                    format: NSLocalizedString("notification_deadline_approaching", comment: ""),
                    timeStr)
            }

            content.sound = .default
            content.categoryIdentifier = "TASK_REMINDER"
            content.userInfo = ["TASK_ID": task.id.uuidString]

            let components = Calendar.current.dateComponents(
                [.year, .month, .day, .hour, .minute], from: triggerDate)
            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)

            let request = UNNotificationRequest(
                identifier: "task_\(task.id.uuidString)_\(idSuffix)",
                content: content,
                trigger: trigger
            )

            do {
                try await UNUserNotificationCenter.current().add(request)
            } catch {
                print("❌ Failed to schedule notification: \(error)")
            }
        }
    }

    /// Cancels all pending notification requests for a generic task.
    ///
    /// - Parameter task: The task item to cancel reminders for.
    func cancelReminders(for task: TaskItem) {
        let identifiers = [
            "task_\(task.id.uuidString)_24h", "task_\(task.id.uuidString)_1h",
            "task_\(task.id.uuidString)_now",
        ]
        UNUserNotificationCenter.current().removePendingNotificationRequests(
            withIdentifiers: identifiers)
    }

    func sendContextSwitchNotification(contextName: String) {
        let content = UNMutableNotificationContent()
        let localizedName = NSLocalizedString("category_\(contextName.lowercased())", comment: "")
        let titleFormat = NSLocalizedString("notification_title", comment: "")
        let bodyFormat = NSLocalizedString("notification_body", comment: "")

        content.title = String(
            format: titleFormat, localizedName.isEmpty ? contextName : localizedName)
        content.body = String(
            format: bodyFormat, localizedName.isEmpty ? contextName : localizedName)
        content.sound = .default

        let request = UNNotificationRequest(
            identifier: "context_switch_\(contextName)",
            content: content,
            trigger: nil
        )

        UNUserNotificationCenter.current().add(request)
    }

    @MainActor
    func sendContextTaskNotification(contextName: String) {
        #if !WIDGET
            let container = SmartTaskApp.sharedModelContainer
            let context = container.mainContext

            let descriptor = FetchDescriptor<TaskItem>(
                predicate: #Predicate<TaskItem> { !$0.isCompleted && $0.category == contextName },
                sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
            )

            do {
                let tasks = try context.fetch(descriptor)
                guard let task = tasks.first else { return }

                let content = UNMutableNotificationContent()
                let localizedName = NSLocalizedString(
                    "category_\(contextName.lowercased())", comment: "")
                let titleFormat = NSLocalizedString("notification_context_task_title", comment: "")
                let bodyFormat = NSLocalizedString("notification_context_task_body", comment: "")

                content.title = String(
                    format: titleFormat, localizedName.isEmpty ? contextName : localizedName)
                content.body = String(format: bodyFormat, task.title)
                content.sound = .default
                content.categoryIdentifier = "TASK_REMINDER"
                content.userInfo = ["TASK_ID": task.id.uuidString]

                let request = UNNotificationRequest(
                    identifier: "context_task_\(contextName)_\(task.id.uuidString)",
                    content: content,
                    trigger: nil
                )

                UNUserNotificationCenter.current().add(request)
            } catch {
                print("❌ Failed to send context task notification: \(error)")
            }
        #endif
    }

    @MainActor
    func userNotificationCenter(
        _ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        if response.actionIdentifier == "COMPLETE_ACTION" {
            let userInfo = response.notification.request.content.userInfo
            if let taskIdString = userInfo["TASK_ID"] as? String,
                let taskId = UUID(uuidString: taskIdString)
            {
                markTaskAsCompleted(id: taskId)
            }
        }
        completionHandler()
    }

    @MainActor
    private func markTaskAsCompleted(id: UUID) {
        #if !WIDGET
            let container = SmartTaskApp.sharedModelContainer
            let context = container.mainContext

            let descriptor = FetchDescriptor<TaskItem>(
                predicate: #Predicate<TaskItem> { $0.id == id }
            )

            do {
                let tasks = try context.fetch(descriptor)
                if let task = tasks.first {
                    task.isCompleted = true
                    try context.save()
                    print("✅ Task \(task.title) marked as completed from notification.")
                    WidgetCenter.shared.reloadAllTimelines()
                }
            } catch {
                print("❌ Failed to complete task from notification: \(error)")
            }
        #endif
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter, willPresent notification: UNNotification,
        withCompletionHandler completionHandler:
            @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        completionHandler([.banner, .sound])
    }
}
