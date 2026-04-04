import CoreGraphics
import Foundation

/// A timestamped hand position sample.
struct TrajectoryPoint {
    let position: CGPoint
    let timestamp: Date
}

/// Ring buffer that stores recent hand positions for dynamic gesture detection.
final class GestureTrajectory {
    private var buffer: [TrajectoryPoint] = []
    private let maxAge: TimeInterval
    private let capacity: Int

    init(capacity: Int = 30, maxAge: TimeInterval = 0.8) {
        self.capacity = capacity
        self.maxAge = maxAge
    }

    var points: [TrajectoryPoint] { buffer }
    var count: Int { buffer.count }
    var isEmpty: Bool { buffer.isEmpty }

    func append(_ position: CGPoint) {
        let point = TrajectoryPoint(position: position, timestamp: Date())

        buffer.append(point)

        // Evict old entries
        if buffer.count > capacity {
            buffer.removeFirst(buffer.count - capacity)
        }

        let cutoff = Date().addingTimeInterval(-maxAge)
        buffer.removeAll { $0.timestamp < cutoff }
    }

    func clear() {
        buffer.removeAll()
    }

    /// Total horizontal displacement from oldest to newest point.
    var horizontalDisplacement: CGFloat {
        guard let first = buffer.first, let last = buffer.last else { return 0 }
        return last.position.x - first.position.x
    }

    /// Total vertical displacement from oldest to newest point.
    var verticalDisplacement: CGFloat {
        guard let first = buffer.first, let last = buffer.last else { return 0 }
        return last.position.y - first.position.y
    }

    /// Duration of the trajectory in seconds.
    var duration: TimeInterval {
        guard let first = buffer.first, let last = buffer.last else { return 0 }
        return last.timestamp.timeIntervalSince(first.timestamp)
    }

    /// Average horizontal velocity (displacement / time).
    var horizontalVelocity: CGFloat {
        guard duration > 0 else { return 0 }
        return horizontalDisplacement / duration
    }

    /// Whether the hand is currently in significant motion.
    var isMoving: Bool {
        guard count >= 3, duration > 0.05 else { return false }
        return abs(horizontalVelocity) > 0.3
    }
}
