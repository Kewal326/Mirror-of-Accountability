import Foundation
import Speech
import Combine
import AVFoundation

class SpeechManager: ObservableObject {
    @Published var transcription = ""
    @Published var isAuthorized = false
    
    private let speechRecognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private let audioEngine = AVAudioEngine()
    
    func requestPermissions() {
        SFSpeechRecognizer.requestAuthorization { status in
            DispatchQueue.main.async {
                self.isAuthorized = (status == .authorized)
            }
        }
    }
    
    func startRecording(target: String, onMatch: @escaping () -> Void) {
        self.stopRecording()
        
        // Move hardware initialization off the Main Thread
        DispatchQueue.global(qos: .userInteractive).async { [weak self] in
            guard let self = self else { return }
            
            do {
                let inputNode = self.audioEngine.inputNode
                self.recognitionRequest = SFSpeechAudioBufferRecognitionRequest()
                guard let recognitionRequest = self.recognitionRequest else { return }
                
                recognitionRequest.shouldReportPartialResults = true
                
                self.recognitionTask = self.speechRecognizer?.recognitionTask(with: recognitionRequest) { result, error in
                    if let result = result {
                        let text = result.bestTranscription.formattedString.lowercased()
                        DispatchQueue.main.async {
                            self.transcription = text
                            if text.contains(target.lowercased()) {
                                self.stopRecording()
                                onMatch()
                            }
                        }
                    }
                    if error != nil { self.stopRecording() }
                }
                
                let recordingFormat = inputNode.outputFormat(forBus: 0)
                inputNode.removeTap(onBus: 0) // Ensure clean tap
                inputNode.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { buffer, _ in
                    self.recognitionRequest?.append(buffer)
                }
                
                self.audioEngine.prepare()
                try self.audioEngine.start()
                print("LOG: Speech engine started alongside camera.")
                
            } catch {
                print("LOG: Speech Error: \(error.localizedDescription)")
                self.stopRecording()
            }
        }
    }
    
    func stopRecording() {
        if audioEngine.isRunning {
            audioEngine.stop()
            audioEngine.inputNode.removeTap(onBus: 0)
        }
        recognitionRequest?.endAudio()
        recognitionTask?.cancel()
        
        recognitionRequest = nil
        recognitionTask = nil
    }
}
