import UserNotifications
import SwiftUI

@MainActor
class NotificationManager: NSObject, ObservableObject {
    static let shared = NotificationManager()
    
    @Published var isAuthorized = false
    
    func requestAuthorization() {
        Task {
            self.setupNotificationCategories()
            let options: UNAuthorizationOptions = [.alert, .sound, .badge]
            do {
                let granted = try await UNUserNotificationCenter.current().requestAuthorization(options: options)
                self.isAuthorized = granted
                if granted {
                    print("Notification permission granted.")
                    self.scheduleNotification()
                } else {
                    print("Notification permission denied.")
                }
            } catch {
                print("Error requesting authorization: \(error)")
            }
        }
    }
    
    func scheduleNotification() {
        let content = UNMutableNotificationContent()
        content.title = "Time to Stretch!"
        content.body = "Take a break and stretch your body."
        content.sound = .default
        content.categoryIdentifier = "STRETCH_CATEGORY"
        
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ["stretch_reminder"])
        
        // 30 minutes interval = 1800 seconds
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1800, repeats: true)
        let request = UNNotificationRequest(identifier: "stretch_reminder", content: content, trigger: trigger)
        
        Task {
            do {
                try await UNUserNotificationCenter.current().add(request)
                print("Notification scheduled successfully.")
            } catch {
                print("Error scheduling notification: \(error)")
            }
        }
    }
    
    func setupNotificationCategories() {
        let snoozeAction = UNNotificationAction(identifier: "SNOOZE_ACTION", title: "Snooze", options: [])
        let completeAction = UNNotificationAction(identifier: "COMPLETE_ACTION", title: "Done", options: [.foreground])
        
        let category = UNNotificationCategory(identifier: "STRETCH_CATEGORY", actions: [snoozeAction, completeAction], intentIdentifiers: [], options: [])
        
        UNUserNotificationCenter.current().setNotificationCategories([category])
    }
    
    
    func scheduleSnoozeNotification() {
        let content = UNMutableNotificationContent()
        content.title = "Snoozed Stretch"
        content.body = "You promised to stretch! Do it now."
        content.sound = .default
        content.categoryIdentifier = "STRETCH_CATEGORY"
        
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 300, repeats: false) // 5 mins
        let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: trigger) // Unique ID for snoozes
        
        Task {
            do {
                try await UNUserNotificationCenter.current().add(request)
                print("Snooze notification scheduled.")
            } catch {
                print("Error scheduling snooze notification: \(error)")
            }
        }
    }
    
    func checkAuthorizationStatus() {
        Task {
            let settings = await UNUserNotificationCenter.current().notificationSettings()
            let status = settings.authorizationStatus
            // Treat authorized, provisional, and ephemeral as allowed to schedule notifications
            switch status {
            case .authorized, .provisional:
                self.isAuthorized = true
            #if compiler(>=6.0)
            case .ephemeral:
                self.isAuthorized = true
            #endif
            default:
                self.isAuthorized = false
            }
            print("Current authorization status: \(status.rawValue)")
        }
    }
    
    func start() {
        UNUserNotificationCenter.current().delegate = self
        setupNotificationCategories()
        checkAuthorizationStatus()
        print("Notification manager started.")
    }
    
    func triggerImmediateNotification() {
        let content = UNMutableNotificationContent()
        content.title = "Test Notification"
        content.body = "Notifications are working!"
        content.sound = .default
        content.categoryIdentifier = "STRETCH_CATEGORY"
        
        let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: nil)
        
        Task {
            do {
                try await UNUserNotificationCenter.current().add(request)
                print("Test notification triggered.")
            } catch {
                print("Error triggering test notification: \(error)")
            }
        }
    }
    
    override init() {
        super.init()
    }
}

extension NotificationManager: @preconcurrency UNUserNotificationCenterDelegate {
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        // Show notification even if app is in foreground
        completionHandler([.banner, .sound, .badge])
    }
    
    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping () -> Void) {
        switch response.actionIdentifier {
        case "SNOOZE_ACTION":
            ObedienceManager.shared.registerSnooze()
            scheduleSnoozeNotification()
            
        case "COMPLETE_ACTION":
            ObedienceManager.shared.registerCompletion()
            
        default:
            break
        }
        completionHandler()
    }
}
