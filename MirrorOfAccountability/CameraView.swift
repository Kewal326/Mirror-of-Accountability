//
//  CameraView.swift
//  MirrorOfAccountability
//
//  Created by Kewal Agrawal on 15/03/26.
//

import SwiftUI
import AVFoundation

struct CameraView: NSViewRepresentable {
    @ObservedObject var pushupManager: PushupManager
    
    func makeNSView(context: Context) -> NSView {
        let view = NSView()
        let session = AVCaptureSession()
        
        guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .front),
              let input = try? AVCaptureDeviceInput(device: device) else { return view }
        
        session.addInput(input)
        
        let output = AVCaptureVideoDataOutput()
        output.setSampleBufferDelegate(context.coordinator, queue: DispatchQueue(label: "videoQueue"))
        session.addOutput(output)
        
        let layer = AVCaptureVideoPreviewLayer(session: session)
        layer.videoGravity = .resizeAspectFill
        view.wantsLayer = true
        view.layer?.addSublayer(layer)
        layer.transform = CATransform3DMakeScale(-1, 1, 1)
        
        DispatchQueue.global(qos: .userInitiated).async {
            session.startRunning()
            DispatchQueue.main.async { layer.frame = view.bounds }
        }
        return view
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(pushupManager: pushupManager)
    }
    
    class Coordinator: NSObject, AVCaptureVideoDataOutputSampleBufferDelegate {
        var pushupManager: PushupManager
        init(pushupManager: PushupManager) { self.pushupManager = pushupManager }
        
        func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
            pushupManager.checkPushup(sampleBuffer: sampleBuffer)
        }
    }
    
    func updateNSView(_ nsView: NSView, context: Context) {
        nsView.layer?.sublayers?.first?.frame = nsView.bounds
    }
}
