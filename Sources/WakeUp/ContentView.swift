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
            
            if let lastDate = obedienceManager.lastActivityDate {
                TimerView(startDate: lastDate)
            }
            
            VStack(spacing: 12) {
                Button("Done / I already stretched") {
                    obedienceManager.registerCompletion()
                }
                .buttonStyle(.borderedProminent)
                .tint(.blue)
                .controlSize(.large)
                
                if !notificationManager.isAuthorized {
                    Button("Enable Notifications") {
                        notificationManager.requestAuthorization()
                    }
                    .buttonStyle(.bordered)
                    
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
        .frame(width: 350, height: 450)
    }
}

struct TimerView: View {
    let startDate: Date
    @State private var now = Date()
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    var body: some View {
        VStack {
            Text("Time since last reminder:")
                .font(.caption)
                .foregroundColor(.secondary)
            Text(timeString(from: startDate, to: now))
                .font(.title2)
                .monospacedDigit()
                .bold()
        }
        .onReceive(timer) { input in
            now = input
        }
    }
    
    func timeString(from: Date, to: Date) -> String {
        let components = Calendar.current.dateComponents([.minute, .second], from: from, to: to)
        return String(format: "%02d:%02d", components.minute ?? 0, components.second ?? 0)
    }
}
