import Foundation
import AppKit
import SwiftUI
import Combine

class LockoutManager: ObservableObject {
    @Published var isLocked = true
    private var failSafe: FailSafeMonitor?
    private var activePanel: LockoutPanel?
    private var activity: NSObjectProtocol?

    init() {
        self.failSafe = FailSafeMonitor(manager: self)
        self.activity = ProcessInfo.processInfo.beginActivity(
            options: [.userInitiated, .latencyCritical],
            reason: "Lockout Monitoring"
        )
        setupSystemObservers()
        launchLockout()
    }
    
    private func setupSystemObservers() {
        let wsCenter = NSWorkspace.shared.notificationCenter
        let dnc = DistributedNotificationCenter.default()
        
        let unlockName = Notification.Name("NSWorkspaceSessionDidUnlockNotification")
        
        wsCenter.addObserver(forName: unlockName, object: nil, queue: .main) { [weak self] _ in
            self?.forceLaunch()
        }
        
        dnc.addObserver(forName: NSNotification.Name("com.apple.screenIsUnlocked"), object: nil, queue: .main) { [weak self] _ in
            self?.forceLaunch()
        }
    }
    
    private func forceLaunch() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            self.launchLockout()
        }
    }
    
    func launchLockout() {
        DispatchQueue.main.async {
            // Clean up old panel before making a new one to prevent engine deadlocks
            if self.activePanel != nil {
                self.activePanel?.orderOut(nil)
                self.activePanel = nil
            }
            
            NSApp.setActivationPolicy(.accessory)
            
            let panel = LockoutPanel(contentRect: NSScreen.main?.frame ?? .zero)
            panel.contentView = NSHostingView(rootView: MainLockOverlay(manager: self))
            self.activePanel = panel
            
            NSApp.setActivationPolicy(.regular)
            NSApp.presentationOptions = [.hideDock, .hideMenuBar, .disableProcessSwitching]
            NSApp.activate(ignoringOtherApps: true)
            
            self.activePanel?.level = .screenSaver
            self.activePanel?.makeKeyAndOrderFront(nil)
            self.activePanel?.orderFrontRegardless()
        }
    }
    
    func unlock() {
        DispatchQueue.main.async {
            NSApp.presentationOptions = []
            NSApp.setActivationPolicy(.accessory)
            self.activePanel?.orderOut(nil)
            self.activePanel = nil
            UserDefaults.standard.set(Date(), forKey: "lastAccessDate")
        }
    }
}
