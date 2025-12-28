import SwiftUI

@main
struct WakeUpApp: App {
    // We will initialize the NotificationManager here later
    @StateObject var notificationManager = NotificationManager.shared
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(notificationManager)
                .onAppear {
                    notificationManager.start()
                }
        }
    }
}
