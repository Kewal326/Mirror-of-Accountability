import SwiftUI

struct ConfessionModule: View {
    @Binding var isDone: Bool
    @ObservedObject var speech: SpeechManager
    @ObservedObject var manager: LockoutManager
    @ObservedObject var pushupManager: PushupManager // Add this line
    var onBack: () -> Void
    
    @State private var showLoseScreen = false
    @State private var countdown = 3

    var body: some View {
        ZStack {
            // FIX: Pass the pushupManager to resolve the error
            CameraView(pushupManager: pushupManager)
                .opacity(0.6)
                .ignoresSafeArea()
            
            Color.black.opacity(0.4).ignoresSafeArea()
            
            if showLoseScreen {
                VStack(spacing: 20) {
                    Text("ACCESS GRANTED").font(.system(size: 40, weight: .black, design: .monospaced)).foregroundColor(.green)
                    Text("YOU LOSE").font(.system(size: 100, weight: .black, design: .monospaced)).foregroundColor(.red)
                    Text("CONTINUE IN... \(countdown)").font(.system(size: 20, weight: .bold, design: .monospaced)).foregroundColor(.white)
                }
            } else {
                VStack(spacing: 20) {
                    HStack {
                        Button("← BACK") {
                            speech.stopRecording()
                            onBack()
                        }
                        .buttonStyle(.plain).foregroundColor(.white).padding()
                        Spacer()
                    }

                    Spacer()

                    VStack(spacing: 30) {
                        Text("SAY THE WORDS:").font(.caption).foregroundColor(.gray)
                        Text("\"I AM A FREAKING LOSER\"")
                            .font(.system(size: 28, weight: .bold, design: .monospaced)).foregroundColor(.white)
                            .multilineTextAlignment(.center).padding(.horizontal)
                    }

                    if !speech.transcription.isEmpty {
                        Text(speech.transcription)
                            .foregroundColor(.yellow)
                            .font(.system(.body, design: .monospaced))
                            .padding().background(Color.black.opacity(0.6)).cornerRadius(10)
                    }
                    Spacer()
                }
            }
        }
        .onAppear {
            speech.startRecording(target: "i am a freaking loser") {
                triggerWinSequence()
            }
        }
        .onDisappear {
            speech.stopRecording()
        }
    }

    private func triggerWinSequence() {
        self.isDone = true
        withAnimation { showLoseScreen = true }
        
        Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { timer in
            if countdown > 1 {
                countdown -= 1
            } else {
                timer.invalidate()
                speech.stopRecording()
                manager.unlock()
            }
        }
    }
}
