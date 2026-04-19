import SwiftUI
import Vision
import AVFoundation
import Combine

@MainActor
class PushupManager: NSObject, ObservableObject {
    @Published var pushupCount: Int = 0
    @Published var feedback: String = "Step back for side profile"
    @Published var isDetected: Bool = false
    
    private enum WorkoutState { case idle, down }
    private var currentState: WorkoutState = .idle
    
    private let videoProcessingQueue = DispatchQueue(label: "com.pushup.cameraQueue", qos: .userInteractive)
    private var isBusy = false
    private let sequenceHandler = VNSequenceRequestHandler()

    func checkPushup(sampleBuffer: CMSampleBuffer) {
        guard !isBusy else { return }
        isBusy = true
        
        videoProcessingQueue.async { [weak self] in
            let request = VNDetectHumanBodyPoseRequest()
            do {
                try self?.sequenceHandler.perform([request], on: sampleBuffer)
                DispatchQueue.main.async {
                    if let observation = request.results?.first {
                        self?.processPose(observation)
                    } else {
                        self?.isDetected = false
                        self?.feedback = "SEARCHING FOR PERSON..."
                    }
                    self?.isBusy = false
                }
            } catch {
                DispatchQueue.main.async { self?.isBusy = false }
            }
        }
    }
    
    private func processPose(_ observation: VNHumanBodyPoseObservation) {
        // 1. Get Landmarks for both sides
        let leftSide = getSidePoints(observation, side: .left)
        let rightSide = getSidePoints(observation, side: .right)
        
        // 2. DYNAMIC SIDE SELECTION: Pick the side with higher confidence (visibility)
        let activeSide = (rightSide.confidence > leftSide.confidence) ? rightSide : leftSide
        
        guard activeSide.confidence > 0.6,
              let s = activeSide.shoulder,
              let e = activeSide.elbow,
              let w = activeSide.wrist,
              let h = activeSide.hip else {
            self.isDetected = false
            return
        }
        
        self.isDetected = true
        
        // 3. POSTURAL GATE (Anti-Phantom Reps)
        // Checks if shoulder and hip are roughly horizontal (y-coords are similar)
        // In Vision, y=0 is bottom, y=1 is top.
        let isHorizontal = abs(s.y - h.y) < 0.20
        
        if !isHorizontal {
            currentState = .idle
            feedback = "GET INTO PLANK POSITION"
            return
        }

        // 4. CALCULATE ELBOW ANGLE
        let angle = calculateAngle(p1: s, p2: e, p3: w)

        // 5. STATE MACHINE LOGIC (Python Logic Replication)
        if angle < 120 {
            if currentState != .down {
                currentState = .down
                feedback = "GOOD DEPTH!"
            }
        } else if angle > 155 && currentState == .down {
            pushupCount += 1
            currentState = .idle // Reset to wait for next down
            feedback = "REP \(pushupCount)!"
        }
    }

    // MARK: - Helper Math
    
    private struct SidePoints {
        var shoulder: CGPoint?, elbow: CGPoint?, wrist: CGPoint?, hip: CGPoint?
        var confidence: Float = 0
    }
    
    private enum BodySide { case left, right }
    
    private func getSidePoints(_ obs: VNHumanBodyPoseObservation, side: BodySide) -> SidePoints {
        let sJoint = side == .left ? VNHumanBodyPoseObservation.JointName.leftShoulder : .rightShoulder
        let eJoint = side == .left ? VNHumanBodyPoseObservation.JointName.leftElbow : .rightElbow
        let wJoint = side == .left ? VNHumanBodyPoseObservation.JointName.leftWrist : .rightWrist
        let hJoint = side == .left ? VNHumanBodyPoseObservation.JointName.leftHip : .rightHip
        
        guard let s = try? obs.recognizedPoint(sJoint), s.confidence > 0.1,
              let e = try? obs.recognizedPoint(eJoint), e.confidence > 0.1,
              let w = try? obs.recognizedPoint(wJoint), w.confidence > 0.1,
              let h = try? obs.recognizedPoint(hJoint), h.confidence > 0.1 else {
            return SidePoints()
        }
        
        return SidePoints(shoulder: s.location, elbow: e.location, wrist: w.location, hip: h.location,
                          confidence: (s.confidence + e.confidence + w.confidence + h.confidence) / 4)
    }

    private func calculateAngle(p1: CGPoint, p2: CGPoint, p3: CGPoint) -> Double {
        let radians = atan2(p3.y - p2.y, p3.x - p2.x) - atan2(p1.y - p2.y, p1.x - p2.x)
        var angle = abs(radians * 180.0 / .pi)
        if angle > 180.0 { angle = 360.0 - angle }
        return angle
    }
    
    func stopTracking() {
        self.isDetected = false
        self.currentState = .idle
    }
}
