import CoreGraphics
import Foundation
import os.log

/// Detects dynamic gestures (swipes) by analyzing the hand trajectory buffer.
final class DynamicGestureDetector {
    private let logger = Logger(subsystem: "com.handy", category: "DynamicGesture")

    /// Minimum horizontal distance (normalized 0-1) for a swipe.
    private let minSwipeDistance: CGFloat = 0.15

    /// Minimum horizontal velocity (normalized units/sec) for a swipe.
    private let minSwipeVelocity: CGFloat = 0.5

    /// Maximum horizontal velocity to filter erratic movements.
    private let maxSwipeVelocity: CGFloat = 5.0

    /// Cooldown after a swipe is detected to prevent double-fires.
    private var lastSwipeTime: Date = .distantPast
    private let swipeCooldown: TimeInterval = 0.8

    /// Analyze the trajectory and return a swipe gesture if detected.
    func detect(trajectory: GestureTrajectory) -> GestureEvent? {
        guard trajectory.count >= 5,
              trajectory.duration > 0.1,
              Date().timeIntervalSince(lastSwipeTime) > swipeCooldown else {
            return nil
        }

        let hDisplacement = trajectory.horizontalDisplacement
        let hVelocity = trajectory.horizontalVelocity

        guard abs(hDisplacement) >= minSwipeDistance,
              abs(hVelocity) >= minSwipeVelocity,
              abs(hVelocity) <= maxSwipeVelocity else {
            return nil
        }

        // Ensure movement is primarily horizontal (not diagonal)
        let vDisplacement = abs(trajectory.verticalDisplacement)
        guard abs(hDisplacement) > vDisplacement * 1.5 else { return nil }

        let gesture: GestureType = hDisplacement > 0 ? .swipeRight : .swipeLeft
        let confidence = Float(min(1.0, abs(hVelocity) / 2.0))

        lastSwipeTime = Date()
        trajectory.clear()

        logger.info("Swipe detected: \(gesture.rawValue), velocity: \(hVelocity)")

        return GestureEvent(gesture: gesture, confidence: confidence, timestamp: Date())
    }
}
