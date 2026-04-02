import AVFoundation
import CoreImage

protocol CameraManagerDelegate: AnyObject {
    func cameraManager(_ manager: CameraManager, didOutput sampleBuffer: CMSampleBuffer)
    func cameraManager(_ manager: CameraManager, didFailWithError error: CameraError)
}

final class CameraManager: NSObject {
    weak var delegate: CameraManagerDelegate?

    private let session = AVCaptureSession()
    private let outputQueue = DispatchQueue(label: "com.handy.camera", qos: .userInteractive)

    var isRunning: Bool { session.isRunning }

    func start() throws {
        guard !session.isRunning else { return }

        session.beginConfiguration()
        session.sessionPreset = .medium

        guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .unspecified) else {
            throw CameraError.noDevice
        }

        let input = try AVCaptureDeviceInput(device: device)
        guard session.canAddInput(input) else {
            throw CameraError.cannotAddInput
        }
        session.addInput(input)

        let output = AVCaptureVideoDataOutput()
        output.alwaysDiscardsLateVideoFrames = true
        output.setSampleBufferDelegate(self, queue: outputQueue)
        guard session.canAddOutput(output) else {
            throw CameraError.cannotAddOutput
        }
        session.addOutput(output)

        session.commitConfiguration()
        session.startRunning()

        observeSessionNotifications()
    }

    func stop() {
        guard session.isRunning else { return }
        session.stopRunning()
        NotificationCenter.default.removeObserver(self)
    }

    private func observeSessionNotifications() {
        NotificationCenter.default.addObserver(
            self, selector: #selector(sessionRuntimeError),
            name: .AVCaptureSessionRuntimeError, object: session
        )
        NotificationCenter.default.addObserver(
            self, selector: #selector(sessionWasInterrupted),
            name: .AVCaptureSessionWasInterrupted, object: session
        )
    }

    @objc private func sessionRuntimeError(_ notification: Notification) {
        delegate?.cameraManager(self, didFailWithError: .disconnected)
    }

    @objc private func sessionWasInterrupted(_ notification: Notification) {
        delegate?.cameraManager(self, didFailWithError: .interrupted)
    }
}

extension CameraManager: AVCaptureVideoDataOutputSampleBufferDelegate {
    func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        delegate?.cameraManager(self, didOutput: sampleBuffer)
    }
}

enum CameraError: LocalizedError {
    case noDevice
    case cannotAddInput
    case cannotAddOutput
    case disconnected
    case interrupted

    var errorDescription: String? {
        switch self {
        case .noDevice: "No camera found. Connect a camera and try again."
        case .cannotAddInput: "Cannot access camera input."
        case .cannotAddOutput: "Cannot configure camera output."
        case .disconnected: "Camera disconnected."
        case .interrupted: "Camera interrupted by another app."
        }
    }
}
