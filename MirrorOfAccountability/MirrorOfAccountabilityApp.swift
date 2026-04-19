import SwiftUI
import AppKit

@main
struct MirrorOfAccountabilityApp: App {
    // This starts the logic the moment the app opens
    @StateObject private var manager = LockoutManager()
    
    var body: some Scene {
        Settings {
            // We use Settings to prevent a default window from appearing
            EmptyView()
        }
    }
}
