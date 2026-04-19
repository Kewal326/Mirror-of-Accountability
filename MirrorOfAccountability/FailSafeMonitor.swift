import AppKit

class FailSafeMonitor {
    private var escapeCount = 0
    private var lastEscapeTime = Date.distantPast
    private weak var manager: LockoutManager?
    
    init(manager: LockoutManager) {
        self.manager = manager
        
        NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            guard let self = self else { return event }
            let requiredFlags: NSEvent.ModifierFlags = [.shift, .control, .option]
            
            // Shift + Control + Option + Escape (Key code 53)
            if event.modifierFlags.contains(requiredFlags) && event.keyCode == 53 {
                let now = Date()
                if now.timeIntervalSince(self.lastEscapeTime) > 2.0 {
                    self.escapeCount = 1
                } else {
                    self.escapeCount += 1
                }
                self.lastEscapeTime = now
                
                if self.escapeCount >= 3 {
                    print("EMERGENCY BYPASS TRIGGERED")
                    DispatchQueue.main.async {
                        self.manager?.unlock()
                    }
                }
                return nil
            }
            return event
        }
    }
}
