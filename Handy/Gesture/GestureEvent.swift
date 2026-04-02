import Foundation

/// A confirmed gesture event after debounce — ready to trigger an action.
struct GestureEvent {
    let gesture: GestureType
    let confidence: Float
    let timestamp: Date
}

/// Debounces raw classification results, only emitting a GestureEvent when
/// the same gesture has been held for a minimum duration.
final class GestureDebouncer {
    private let requiredDuration: TimeInterval
    private let confidenceThreshold: Float

    private var currentGesture: GestureType = .unknown
    private var gestureStartTime: Date?
    private var lastEmittedGesture: GestureType = .unknown

    init(requiredDuration: TimeInterval = 0.5, confidenceThreshold: Float = 0.7) {
        self.requiredDuration = requiredDuration
        self.confidenceThreshold = confidenceThreshold
    }

    /// Feed a classification result. Returns a GestureEvent if the gesture
    /// has been held long enough and hasn't already been emitted.
    func update(with result: ClassificationResult) -> GestureEvent? {
        guard result.confidence >= confidenceThreshold, result.gesture != .unknown else {
            reset()
            return nil
        }

        let now = Date()

        if result.gesture != currentGesture {
            // Gesture changed — start tracking new one
            currentGesture = result.gesture
            gestureStartTime = now
            return nil
        }

        guard let startTime = gestureStartTime else { return nil }

        let held = now.timeIntervalSince(startTime)
        if held >= requiredDuration && currentGesture != lastEmittedGesture {
            lastEmittedGesture = currentGesture
            return GestureEvent(gesture: currentGesture, confidence: result.confidence, timestamp: now)
        }

        return nil
    }

    private func reset() {
        currentGesture = .unknown
        gestureStartTime = nil
        lastEmittedGesture = .unknown
    }
}
