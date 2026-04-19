import SwiftUI

struct PushupModule: View {
    @Binding var isDone: Bool
    @ObservedObject var manager: LockoutManager
    var onBack: () -> Void
    
    @StateObject private var pushupTracker = PushupManager()
    @State private var isSuccess = false
    
    let targetPushups: Int
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            VStack(spacing: 15) {
                // Header
                HStack {
                    Button("← BACK") { onBack() }
                        .buttonStyle(.plain)
                        .foregroundColor(.gray)
                    Spacer()
                    Text("PUSHUP CHALLENGE")
                        .font(.system(.headline, design: .monospaced))
                        .foregroundColor(.red)
                    Spacer()
                }
                .padding(.horizontal)

                // Camera View
                ZStack {
                    CameraView(pushupManager: pushupTracker)
                        .cornerRadius(15)
                        .overlay(
                            RoundedRectangle(cornerRadius: 15)
                                .stroke(isSuccess ? Color.green : (pushupTracker.isDetected ? Color.blue : Color.red), lineWidth: 5)
                        )
                    
                    if isSuccess {
                        Color.black.opacity(0.8)
                            .cornerRadius(15)
                        Text("CHALLENGE COMPLETE")
                            .font(.system(size: 30, weight: .black, design: .monospaced))
                            .foregroundColor(.green)
                    }
                }
                .padding(.horizontal)
                
                // Stats Footer
                HStack(spacing: 60) {
                    VStack {
                        Text("PUSHUPS").font(.caption).foregroundColor(.gray)
                        Text("\(pushupTracker.pushupCount) / \(targetPushups)")
                            .font(.system(size: 50, weight: .bold))
                            .foregroundColor(isSuccess ? .green : .white)
                    }
                    VStack {
                        Text("STATUS").font(.caption).foregroundColor(.gray)
                        Text(pushupTracker.feedback)
                            .foregroundColor(pushupTracker.isDetected ? .green : .yellow)
                            .bold()
                            .multilineTextAlignment(.center)
                    }
                }
                .padding(.bottom, 20)
            }
        }
        .onChange(of: pushupTracker.pushupCount) { oldValue, newValue in
            if newValue >= targetPushups && !isSuccess {
                handleSuccess()
            }
        }
    }
    
    func handleSuccess() {
        isSuccess = true
        pushupTracker.stopTracking()
        
        // Directly unlock after a brief "Success" pause
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            self.isDone = true
            manager.unlock() // This is what actually unlocks the Mac
        }
    }
}
