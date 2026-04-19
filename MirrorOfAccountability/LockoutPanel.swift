import AppKit
import SwiftUI

class LockoutPanel: NSPanel {
    init(contentRect: NSRect) {
        super.init(contentRect: contentRect,
                   styleMask: [.borderless, .fullSizeContentView],
                   backing: .buffered, defer: false)
        
        self.isReleasedWhenClosed = false
        self.backgroundColor = .black
        
        // Level .screenSaver is higher than .statusBar or .floating
        self.level = .screenSaver
        self.isFloatingPanel = true
        
        // canJoinAllSpaces: Appears on every desktop
        // stationary: Doesn't move during space transitions
        // ignoresCycle: Won't show up in standard window cycling
        self.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]
        
        // Prevents the panel from hiding if the app loses focus
        self.hidesOnDeactivate = false
    }
    
    // Allows the window to receive typing/keyboard input
    override var canBecomeKey: Bool { return true }
    override var canBecomeMain: Bool { return true }
}
