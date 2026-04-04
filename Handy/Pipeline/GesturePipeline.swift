import SwiftUI
import CoreMedia
import os.log

/// Orchestrates the full pipeline: camera → detection → classification → debounce → action.
/// Also publishes state for the preview window and menubar UI.
final class GesturePipeline: ObservableObject {
    // MARK: - Published state

    @Published var isRunning = false
    @Published var currentPose: HandPose?
    @Published var currentClassification: ClassificationResult?
    @Published var lastGestureEvent: GestureEvent?
    @Published var fps: Double = 0
    @Published var error: String?

    // MARK: - Pipeline components

    private let camera = CameraManager()
    private let detector = HandDetector()
    private let classifier = GestureClassifier()
    private let debouncer = GestureDebouncer()
    private let trajectory = GestureTrajectory()
    private let dynamicDetector = DynamicGestureDetector()
    private let actionMapper: ActionMapper
    private let mediaController = MediaController()
    private let logger = Logger(subsystem: "com.handy", category: "Pipeline")

    // MARK: - Feedback overlay

    var onGestureConfirmed: ((GestureEvent) -> Void)?

    // MARK: - FPS tracking

    private var frameCount = 0
    private var lastFPSUpdate = Date()

    init() {
        actionMapper = ActionMapper(mediaController: mediaController)
    }

    // MARK: - Control

    func start() {
        guard !isRunning else { return }

        Task {
            let granted = await CameraPermission.request()
            guard granted else {
                await MainActor.run {
                    self.error = "Camera permission denied. Open System Settings > Privacy > Camera to grant access."
                }
                return
            }

            do {
                camera.delegate = self
                try camera.start()
                await MainActor.run {
                    self.isRunning = true
                    self.error = nil
                }
                logger.info("Pipeline started")
            } catch {
                await MainActor.run {
                    self.error = error.localizedDescription
                }
                logger.error("Pipeline start failed: \(error.localizedDescription)")
            }
        }
    }

    func stop() {
        camera.stop()
        trajectory.clear()
        DispatchQueue.main.async {
            self.isRunning = false
            self.currentPose = nil
            self.currentClassification = nil
            self.fps = 0
        }
        logger.info("Pipeline stopped")
    }

    // MARK: - FPS calculation

    private func updateFPS() {
        frameCount += 1
        let now = Date()
        let elapsed = now.timeIntervalSince(lastFPSUpdate)
        if elapsed >= 1.0 {
            let currentFPS = Double(frameCount) / elapsed
            DispatchQueue.main.async {
                self.fps = currentFPS
            }
            frameCount = 0
            lastFPSUpdate = now
        }
    }
}

// MARK: - Camera delegate

extension GesturePipeline: CameraManagerDelegate {
    func cameraManager(_ manager: CameraManager, didOutput sampleBuffer: CMSampleBuffer) {
        updateFPS()

        let pose = detector.detect(in: sampleBuffer)

        var classification: ClassificationResult?
        var event: GestureEvent?

        if let pose {
            // Feed trajectory for dynamic gesture detection
            if let wrist = pose.wrist {
                trajectory.append(wrist)
            }

            // Check for dynamic gestures (swipes) first — they take priority
            // This prevents static gestures from firing during hand movement
            if trajectory.isMoving {
                if let swipeEvent = dynamicDetector.detect(trajectory: trajectory) {
                    event = swipeEvent
                    classification = ClassificationResult(gesture: swipeEvent.gesture, confidence: swipeEvent.confidence)
                } else {
                    // Hand is moving but no swipe confirmed yet — suppress static classification
                    classification = ClassificationResult(gesture: .unknown, confidence: 0.0)
                }
            } else {
                // Hand is relatively still — classify static gesture
                let result = classifier.classify(pose)
                classification = result
                event = debouncer.update(with: result)
            }
        } else {
            classification = nil
            event = nil
            trajectory.clear()
        }

        DispatchQueue.main.async {
            self.currentPose = pose
            self.currentClassification = classification
        }

        if let event {
            logger.info("Gesture confirmed: \(event.gesture.rawValue) (confidence: \(event.confidence))")
            handleGestureEvent(event)
        }
    }

    func cameraManager(_ manager: CameraManager, didFailWithError error: CameraError) {
        logger.error("Camera error: \(error.localizedDescription)")
        DispatchQueue.main.async {
            self.error = error.localizedDescription
            self.isRunning = false
            self.currentPose = nil
            self.currentClassification = nil
            self.fps = 0
        }
    }

    private func handleGestureEvent(_ event: GestureEvent) {
        DispatchQueue.main.async {
            self.lastGestureEvent = event
        }

        actionMapper.execute(event.gesture)
        onGestureConfirmed?(event)
    }
}
