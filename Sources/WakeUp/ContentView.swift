import SwiftUI

struct ContentView: View {
    @EnvironmentObject var notificationManager: NotificationManager
    @ObservedObject var obedienceManager = ObedienceManager.shared
    
    var body: some View {
        VStack(spacing: 30) {
            Text("Wake Up")
                .font(.largeTitle)
                .bold()
            
            if obedienceManager.isSad {
                Text("☹️")
                    .font(.system(size: 80))
                Text("I am sad because you don't stretch.")
                    .foregroundColor(.red)
                    .multilineTextAlignment(.center)
            } else {
                Text("🙂")
                    .font(.system(size: 80))
                Text("Keep it up!")
                    .foregroundColor(.green)
            }
            
            VStack {
                Text("Obedience Score: \(obedienceManager.obedienceScore)")
                    .font(.headline)
                ProgressView(value: Double(obedienceManager.obedienceScore), total: 100)
                    .padding(.horizontal)
            }
            
            VStack(spacing: 12) {
                if !notificationManager.isAuthorized {
                    Button("Enable Notifications") {
                        notificationManager.requestAuthorization()
                    }
                    .buttonStyle(.borderedProminent)
                    
                    Button("Check Permission Again") {
                        notificationManager.checkAuthorizationStatus()
                    }
                    .buttonStyle(.bordered)
                } else {
                    Text("Next reminder in 30 minutes")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Button("Force Test Notification") {
                    notificationManager.triggerImmediateNotification()
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
            }
            
            // Debug controls
            Divider()
            HStack {
                Button("Test Snooze") {
                    obedienceManager.registerSnooze()
                }
                Button("Reset") {
                    obedienceManager.obedienceScore = 100
                    obedienceManager.consecutiveSnoozes = 0
                }
            }
            .font(.caption)
        }
        .padding()
        .frame(width: 350, height: 400)
    }
}
