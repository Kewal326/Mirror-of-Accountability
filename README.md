# Mirror of Accountability 🪞💪

**Mirror of Accountability** is a macOS productivity tool designed to enforce personal discipline. It locks your system interface and requires a physical or verbal "toll" to regain access, ensuring you stay committed to your goals.

## How It Works

The app monitors system unlock events. When you open your Mac, the Mirror of Accountability takes over the screen, hiding the Dock and Menu Bar. To unlock your computer, you must choose and complete one of two challenges:

1.  **Pushup Challenge**: Uses real-time computer vision (Apple Vision Framework) to detect and count pushups. You must reach your set target with proper form to unlock.
2.  **Confession Module**: Uses Speech Recognition to listen for a specific phrase of accountability. Once the "confession" is verified, access is granted.

## Features

-   **Dynamic Goal Setting**: Set your required pushup count (minimum 2) directly from the lock screen.
-   **Pose Estimation**: Intelligent tracking that ensures you are in a proper plank position before counting reps.
-   **Voice Recognition**: Hands-free unlocking via verbal verification.
-   **System-Level Lock**: Designed to stay on top of all windows and spaces to prevent easy bypass.

## Installation & Setup

### For Users (Download the App)
1.  Go to the **Releases** section of this GitHub repository.
2.  Download the `MirrorOfAccountability.zip` file.
3.  Unzip the file and move `MirrorOfAccountability.app` to your **Applications** folder.
4.  **First Launch**: Right-click the app and select **Done** (this bypasses the macOS unsigned developer warning).
5.  **Authorize:** Go to your Mac's System Settings > Privacy & Security.
6.  **Open Anyway:** Scroll down to the Security section. You will see a note saying the app was blocked. Click the Open Anyway button and enter your password.
7.  **Permissions**: Grant access to the **Camera**, **Microphone**, and **Speech Recognition** when prompted.

### For Developers (Build from Source)
1.  Clone this repository: `git clone https://github.com/yourusername/MirrorOfAccountability.git`
2.  Open `MirrorOfAccountability.xcodeproj` in Xcode 15+.
3.  Ensure your build target is set to **My Mac**.
4.  Press `Cmd + R` to build and run.

## Requirements
-   **macOS**: 13.0 (Ventura) or later.
-   **Hardware**: Built-in or external FaceTime/Webcam and Microphone.

---
*Built for personal accountability and productivity.*
