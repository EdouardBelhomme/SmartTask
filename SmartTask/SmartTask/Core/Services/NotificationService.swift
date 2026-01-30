//
//  NotificationService.swift
//  SmartTask
//
//  Created by BMad Agent on 28/01/2026.
//

import Foundation
import UserNotifications

class NotificationService {
    static let shared = NotificationService()
    
    private init() {}
    
    func requestPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if granted {
                print("Notification permission granted.")
            } else if let error = error {
                print("Notification permission error: \(error.localizedDescription)")
            }
        }
    }
    
    func sendContextSwitchNotification(contextName: String) {
        let content = UNMutableNotificationContent()
        content.title = "Mode \(contextName) activé"
        content.body = "Bienvenue à \(contextName). Vos tâches ont été filtrées."
        content.sound = .default
        
        let request = UNNotificationRequest(
            identifier: UUID().uuidString,
            content: content,
            trigger: nil // Deliver immediately
        )
        
        UNUserNotificationCenter.current().add(request)
    }
}
