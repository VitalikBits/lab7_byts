import SwiftUI
import UserNotifications
import UIKit

struct NotificationSettingsView: View {
    
    @AppStorage("notificationInterval")
    private var interval = 5
    
    @AppStorage("notificationsEnabled")
    private var isEnabled = false
    
    @State private var status: UNAuthorizationStatus = .notDetermined
    @State private var message = ""
    
    @Environment(\.openURL) private var openURL
    @Environment(\.scenePhase) private var scenePhase
    
    private let manager = NotificationManager.shared
    
    var body: some View {
        Section("Сповіщення") {
            
            Stepper(value: $interval, in: 1...60) {
                Text("Інтервал: \(interval) хв")
            }
            
            Button(isEnabled ? "Оновити таймер" : "Увімкнути сповіщення") {
                Task {
                    await enableNotifications()
                }
            }
            
            if isEnabled {
                Button("Вимкнути сповіщення", role: .destructive) {
                    manager.cancelNotifications()
                    isEnabled = false
                    message = "Сповіщення вимкнено"
                }
            }
            
            if status == .denied {
                Text("Доступ до сповіщень заборонено")
                    .foregroundStyle(.red)
                
                Button("Відкрити системні налаштування") {
                    if let url = URL(
                        string: UIApplication.openSettingsURLString
                    ) {
                        openURL(url)
                    }
                }
            }
            
            if !message.isEmpty {
                Text(message)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .task(id: scenePhase) {
            if scenePhase == .active {
                status = await manager.getAuthorizationStatus()
                
                if status == .denied {
                    manager.cancelNotifications()
                    isEnabled = false
                    message = "Надайте дозвіл у налаштуваннях iPhone"
                }
            }
        }
    }
    
    // Запит дозволу та запуск таймера
    private func enableNotifications() async {
        status = await manager.getAuthorizationStatus()
        
        if status == .notDetermined {
            _ = await manager.requestPermission()
            status = await manager.getAuthorizationStatus()
        }
        
        guard status == .authorized ||
              status == .provisional ||
              status == .ephemeral else {
            manager.cancelNotifications()
            isEnabled = false
            message = "Немає дозволу на сповіщення"
            return
        }
        
        do {
            try await manager.scheduleNotification(minutes: interval)
            isEnabled = true
            message = "Сповіщення кожні \(interval) хв"
        } catch {
            message = "Помилка планування сповіщень"
        }
    }
}
