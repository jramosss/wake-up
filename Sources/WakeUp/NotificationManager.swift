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
                    self.sendImmediateStretchReminder()
                } else {
                    print("Notification permission denied.")
                }
            } catch {
                print("Error requesting authorization: \(error)")
            }
        }
    }
    

    
    func setupNotificationCategories() {
        let snoozeAction = UNNotificationAction(identifier: "SNOOZE_ACTION", title: "Snooze 5 mins", options: [])
        let completeAction = UNNotificationAction(identifier: "COMPLETE_ACTION", title: "Done", options: [.foreground])
        
        let category = UNNotificationCategory(identifier: "STRETCH_CATEGORY", actions: [completeAction, snoozeAction], intentIdentifiers: [], options: [])
        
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
    
    func isSystemActive() -> Bool {
        // Check idle time (seconds since last user input)
        let idleTime = CGEventSource.secondsSinceLastEventType(.combinedSessionState, eventType: .keyDown)
        
        // If idle for more than 5 minutes, assume not active
        if idleTime > 300 {
            print("System inactive (idle for \(Int(idleTime))s)")
            return false
        }
        
        // Also check if the screen is locked (session is inactive)
        // Using CGSessionCopyCurrentDictionary if possible, or just checking if CGEventSource is accessible.
        // A more modern way is checking for "com.apple.screenIsLocked" but that's notification based.
        // For a polling check, we check if the session is "on-console" and not locked.
        if let sessionInfo = CGSessionCopyCurrentDictionary() as? [String: Any] {
            if let isLocked = sessionInfo["CGSSessionScreenIsLocked"] as? Bool, isLocked {
                print("System inactive (screen locked)")
                return false
            }
        }
        
        return true
    }
    
    // Timer to manage recurring checks
    private var activityTimer: Timer?
    
    func start() {
        UNUserNotificationCenter.current().delegate = self
        setupNotificationCategories()
        checkAuthorizationStatus()
        
        // Start a 30-minute timer for activity checks
        activityTimer?.invalidate()
        activityTimer = Timer.scheduledTimer(withTimeInterval: 1800, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.handleRecurringTimer()
            }
        }
        
        print("Notification manager started with 30-min check timer.")
    }
    
    private func handleRecurringTimer() {
        if isSystemActive() {
            print("System active, sending stretch reminder.")
            sendImmediateStretchReminder()
        } else {
            print("System inactive, skipping stretch reminder.")
        }
    }
    
    private func sendImmediateStretchReminder() {
        let content = UNMutableNotificationContent()
        content.title = "Stretch!"
        content.body = "Time to stretch those muscles."
        content.sound = .default
        content.categoryIdentifier = "STRETCH_CATEGORY"
        
        ObedienceManager.shared.lastActivityDate = Date()
        
        let request = UNNotificationRequest(identifier: "stretch_reminder_\(Date().timeIntervalSince1970)", content: content, trigger: nil)
        
        Task {
            do {
                try await UNUserNotificationCenter.current().add(request)
                print("Immediate stretch reminder sent.")
            } catch {
                print("Error sending reminder: \(error)")
            }
        }
    }
    
    func triggerImmediateNotification() {
        sendImmediateStretchReminder()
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
