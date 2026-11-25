import Foundation
import UserNotifications

final class NotificationManager {
    
    static let shared = NotificationManager()
    
    private let center = UNUserNotificationCenter.current()
    private let notificationID = "apodReminder"
    
    private init() {}
    
    // Запит дозволу на надсилання сповіщень
    func requestPermission() async -> Bool {
        do {
            return try await center.requestAuthorization(
                options: [.alert, .sound, .badge]
            )
        } catch {
            print("Authorization error: \(error)")
            return false
        }
    }
    
    // Перевірка поточного статусу дозволу
    func getAuthorizationStatus() async -> UNAuthorizationStatus {
        let settings = await center.notificationSettings()
        return settings.authorizationStatus
    }
    
    // Планування періодичних сповіщень
    func scheduleNotification(minutes: Int) async throws {
        guard minutes >= 1 else { return }
        
        let content = UNMutableNotificationContent()
        content.title = "NASA APOD"
        content.body = "Time to explore the universe!"
        content.sound = .default
        
        let trigger = UNTimeIntervalNotificationTrigger(
            timeInterval: Double(minutes) * 60,
            repeats: true
        )
        
        let request = UNNotificationRequest(
            identifier: notificationID,
            content: content,
            trigger: trigger
        )
        
        try await center.add(request)
    }
    
    // Скасування запланованих сповіщень
    func cancelNotifications() {
        center.removePendingNotificationRequests(
            withIdentifiers: [notificationID]
        )
    }
}
