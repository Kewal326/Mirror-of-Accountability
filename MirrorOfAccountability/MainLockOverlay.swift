import SwiftUI
import AVFoundation

enum LockoutMode {
    case menu, pushups, confession
}

struct MainLockOverlay: View {
    @ObservedObject var manager: LockoutManager
    @StateObject private var speech = SpeechManager()
    @StateObject private var pushupManager = PushupManager()
    
    @State private var currentMode: LockoutMode = .menu  
    @State private var pushupsDone = false
    @State private var confessionDone = false
    
    @State private var targetPushups: Int = 5
    @State private var isTargetLocked: Bool = false
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            VStack(spacing: 40) {
                if currentMode == .menu {
                    // --- MAIN HUB ---
                    // Inside the 'if currentMode == .menu' block in MainLockOverlay.swift
                    // Replace the previous Stepper/Target code with this high-visibility version
                    VStack(spacing: 10) {
                        Text(isTargetLocked ? "GOAL LOCKED" : "SET YOUR GOAL")
                            .font(.system(.caption, design: .monospaced))
                            .foregroundColor(isTargetLocked ? .red : .gray)

                        HStack(spacing: 20) {
                            // Decrement Button
                            Button(action: { if targetPushups > 2 { targetPushups -= 1 } }) {
                                Image(systemName: "minus.circle.fill")
                                    .font(.system(size: 25))
                            }
                            .buttonStyle(.plain)
                            .foregroundColor(isTargetLocked ? .gray : .yellow)
                            .disabled(isTargetLocked) // Disable logic

                            // Large Highlighted Count
                            Text("\(targetPushups)")
                                .font(.system(size: 60, weight: .black, design: .monospaced))
                                .foregroundColor(isTargetLocked ? .white.opacity(0.5) : .yellow)
                                .frame(width: 100)

                            // Increment Button
                            Button(action: { if targetPushups < 50 { targetPushups += 1 } }) {
                                Image(systemName: "plus.circle.fill")
                                    .font(.system(size: 25))
                            }
                            .buttonStyle(.plain)
                            .foregroundColor(isTargetLocked ? .gray : .yellow)
                            .disabled(isTargetLocked) // Disable logic
                        }
                    }
                    .padding(.vertical, 20)  
                    
                    Text("THE MIRROR OF ACCOUNTABILITY")
                        .font(.system(size: 28, weight: .black, design: .monospaced))
                        .foregroundColor(.red)
                        .padding(.top, 50)
                    
                    HStack(spacing: 50) {
                        MenuCard(
                            title: "RECORD PUSHUP",
                            icon: "figure.cross.training",
                            isDone: pushupsDone
                        ) {
                            isTargetLocked = true
                            currentMode = .pushups
                        }
                        
                        MenuCard(
                                title: "CONFESSION",       // Changed from "RECORD PUSHUP"
                                icon: "waveform.circle",    // Changed icon to match speech
                                isDone: confessionDone
                            ) {
                                currentMode = .confession
                            }
                    }
                    
                    // Button only appears if you chose to manually unlock after finishing both
                    if pushupsDone && confessionDone {
                        Button(action: {
                            manager.unlock()
                        }) {
                            Text("INITIATE UNLOCK")
                                .font(.system(.title2, design: .monospaced))
                                .fontWeight(.bold)
                                .padding()
                                .frame(width: 300)
                                .background(Color.green)
                                .foregroundColor(.black)
                                .cornerRadius(10)
                        }
                        .buttonStyle(.plain)
                    } else {
                        Text("COMPLETION REQUIRED FOR ACCESS")
                            .font(.system(.caption, design: .monospaced))
                            .foregroundColor(.white.opacity(0.4))
                    }
                    
                    Spacer()
                    
                } else if currentMode == .pushups {
                    // --- PUSHUP MODULE ---
                    // Now passing 'manager' so it can unlock directly
                    PushupModule(
                        isDone: $pushupsDone,
                        manager: manager,
                        onBack: { currentMode = .menu },
                        targetPushups: targetPushups 
                    )
                    
                } else if currentMode == .confession {
                    // --- CONFESSION MODULE ---
                    ConfessionModule(
                        isDone: $confessionDone,
                        speech: speech,
                        manager: manager,
                        pushupManager: pushupManager,
                        onBack: { currentMode = .menu }
                    )
                }
            }
        }
        .onAppear {
            // Request permissions at the very start
            AVCaptureDevice.requestAccess(for: .video) { _ in }
            speech.requestPermissions()
        }
    }
}

// Reusable Menu Button Component
struct MenuCard: View {
    let title: String
    let icon: String
    let isDone: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 20) {
                Image(systemName: isDone ? "checkmark.circle.fill" : icon)
                    .font(.system(size: 60))
                Text(title)
                    .font(.system(.headline, design: .monospaced))
            }
            .frame(width: 250, height: 250) 
            .background(isDone ? Color.green.opacity(0.2) : Color.white.opacity(0.05))
            .foregroundColor(isDone ? .green : .white)
            .cornerRadius(20)
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(isDone ? Color.green : Color.white.opacity(0.2), lineWidth: 2)
            )
        }
        .buttonStyle(.plain)
    }
}
