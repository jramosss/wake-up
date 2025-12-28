# 🧘‍♂️ Wake Up

**Wake Up** is a cheeky macOS utility designed to keep you moving. It reminds you to stretch every 30 minutes, but with a twist: it tracks your "Obedience Score." If you ignore the reminders or snooze too much, the app literalizes its disappointment.

![App Icon](icon.png)

## ✨ Features

-   **⏱️ Smart Reminders**: Periodically nagged to stretch every 30 minutes.
-   **🤖 Activity Awareness**: Only bothers you if you're actually at your computer (checks idle time and screen lock status).
-   **📈 Obedience System**: 
    -   Starts at **100**.
    -   **+5 points** for every completed stretch.
    -   **-10 points** if you snooze more than twice in a row.
-   **☹️ Emotional Feedback**: If your score drops below 30, the app gets sad. Don't make the app sad.
-   **🚀 Menu Bar Integration**: A small "figure stretch" icon lives in your menu bar for quick access.
-   **🔔 Interactive Notifications**: Complete or snooze directly from the macOS notification.

## 🛠️ Installation & Usage

### Prerequisites
- macOS 12.0 or later.
- Swift toolchain (Xcode or Command Line Tools).

### 🏗️ Build and Run
The project includes a convenient `run.sh` script that handles building the Swift package, packaging it into a `.app` bundle, signing it (required for notifications), and launching it.

```bash
chmod +x run.sh
./run.sh
```

### 📦 Install to Applications
To move the built app to your `/Applications` folder:

```bash
./install.sh
```

## 🖥️ Project Structure

-   **`ContentView.swift`**: The main UI, featuring the score progress bar and the current mood of the app.
-   **`NotificationManager.swift`**: Handles scheduling, activity polling, and user interactions with notifications.
-   **`ObedienceManager.swift`**: The "brain" that tracks your score and punishes your laziness.
-   **`WakeUpApp.swift`**: Application entry point and menu bar setup.

## 🧪 Debugging
The app includes debug controls in the main window to:
-   **Test Snooze**: Manually trigger a snooze event.
-   **Force Test Notification**: Trigger a stretch reminder immediately.
-   **Reset**: Wipe your shame and return to a 100 obedience score.

---
*Stay stretched. Stay obedient.*
